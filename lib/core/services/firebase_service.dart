import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import '../models/models.dart';

/// Result wrapper so auth failures never crash the UI.
class AuthResult {
  final bool ok;
  final String? erreur;
  final Utilisateur? utilisateur;
  final String? message; // info message on success (e.g. "e-mail envoyé")

  const AuthResult._(this.ok, this.erreur, this.utilisateur, this.message);

  factory AuthResult.ok(Utilisateur u, {String? message}) =>
      AuthResult._(true, null, u, message);

  /// Success without a user object (password reset / deletion flows).
  factory AuthResult.fait({String? message}) =>
      AuthResult._(true, null, null, message);

  factory AuthResult.echec(String e) =>
      AuthResult._(false, e, null, null);
}

/// Live Firebase backend (master spec §3): Auth + Firestore with the
/// collections /users/{uid}, /users/{uid}/injury_assessments,
/// /users/{uid}/recovery_plans, /users/{uid}/daily_sessions, /articles.
class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  // ── Auth ──────────────────────────────────────────────────────────────

  Future<AuthResult> connexion({
    required String email,
    required String motDePasse,
  }) async {
    try {
      // Step 1: Authenticate directly with Firebase Authentication.
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: motDePasse,
      );

      final firebaseUser = cred.user;

      if (firebaseUser == null) {
        return AuthResult.echec('Utilisateur introuvable.');
      }

      debugPrint('MYOVIA AUTH: Login successful.');

      // Step 2: Load profile independently.
      // A Firestore failure must not cancel authentication.
      final utilisateur = await _chargerProfil(
        firebaseUser.uid,
        fallbackEmail: firebaseUser.email ?? email,
      );

      return AuthResult.ok(utilisateur);
    } on FirebaseAuthException catch (e) {
      debugPrint('MYOVIA AUTH ERROR: ${e.code}');
      return AuthResult.echec(_message(e));
    } catch (e) {
      debugPrint('MYOVIA LOGIN ERROR: $e');
      return AuthResult.echec(
        'Erreur inattendue pendant la connexion.',
      );
    }
  }

Future<AuthResult> inscription({
    required String nom,
    required String email,
    required String motDePasse,
    required DateTime? dateNaissance,
    String telephone = '',
  }) async {
    try {
      // Create Firebase Authentication account.
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: motDePasse,
      );

      final firebaseUser = cred.user;

      if (firebaseUser == null) {
        return AuthResult.echec(
          'Impossible de créer le compte.',
        );
      }

      final u = Utilisateur(
        uid: firebaseUser.uid,
        nom: nom,
        email: email.trim(),
        telephone: telephone.trim(),
        dateNaissance: dateNaissance,
      );

      // Preserve the name in Firebase Authentication too.
      await firebaseUser.updateDisplayName(nom);

      // Save the Firestore profile independently.
      try {
        // FieldValue.delete() est interdit dans un set() sans merge :
        // il faisait echouer cette ecriture a chaque inscription.
        await _db.collection('users').doc(u.uid).set({
          ...u.toMap(),
          'creeLe': FieldValue.serverTimestamp(),
        });

        debugPrint('MYOVIA: User profile saved in Firestore.');
      } catch (e) {
        debugPrint('MYOVIA PROFILE SAVE WARNING: $e');
      }

      return AuthResult.ok(
        u,
        message: 'Compte créé avec succès.',
      );
    } on FirebaseAuthException catch (e) {
      debugPrint('MYOVIA SIGNUP ERROR: ${e.code}');
      return AuthResult.echec(_message(e));
    } catch (e) {
      debugPrint('MYOVIA SIGNUP ERROR: $e');
      return AuthResult.echec(
        'Erreur pendant la création du compte.',
      );
    }
  }

  Future<AuthResult> reinitialiserMotDePasse(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return AuthResult.fait(
          message: 'Un e-mail de réinitialisation vous a été envoyé.');
    } on FirebaseAuthException catch (e) {
      return AuthResult.echec(_message(e));
    } catch (e) {
      debugPrint('MYOVIA RESET ERROR: $e');
      return AuthResult.echec('Envoi impossible. Réessayez plus tard.');
    }
  }

  Future<AuthResult> changerMotDePasse({
    required String actuel,
    required String nouveau,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user?.email == null) {
        return AuthResult.echec('Aucun utilisateur connecté.');
      }
      final cred = EmailAuthProvider.credential(
          email: user!.email!, password: actuel);
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(nouveau);
      return AuthResult.fait(message: 'Mot de passe modifié.');
    } on FirebaseAuthException catch (e) {
      return AuthResult.echec(_message(e));
    } catch (e) {
      debugPrint('MYOVIA PASSWORD ERROR: $e');
      return AuthResult.echec('Modification impossible. Réessayez plus tard.');
    }
  }

  Future<void> deconnexion() => _auth.signOut();

  /// Supprime TOUTES les donnees de l'utilisateur puis son compte Auth.
  /// Ordre : verification connexion recente -> donnees medicales
  /// (sous-collections) -> profil -> compte Firebase Auth.
  Future<AuthResult> supprimerCompte() async {
    final user = _auth.currentUser;
    if (user == null) return AuthResult.echec('Aucun utilisateur connecté.');

    // Firebase exige une connexion recente pour supprimer un compte.
    // On verifie AVANT d'effacer quoi que ce soit.
    final derniere = user.metadata.lastSignInTime;
    if (derniere == null ||
        DateTime.now().difference(derniere) > const Duration(minutes: 5)) {
      return AuthResult.echec(_reconnexionRequise);
    }

    try {
      final userDoc = _db.collection('users').doc(user.uid);
      for (final c in const [
        'injury_assessments',
        'recovery_plans',
        'daily_sessions',
      ]) {
        final snap = await userDoc.collection(c).get();
        // Un batch Firestore accepte 500 operations maximum.
        for (var i = 0; i < snap.docs.length; i += 400) {
          final batch = _db.batch();
          for (final d in snap.docs.skip(i).take(400)) {
            batch.delete(d.reference);
          }
          await batch.commit();
        }
      }
      await userDoc.delete();
      await user.delete();
      return AuthResult.fait(message: 'Compte supprimé.');
    } on FirebaseAuthException catch (e) {
      return AuthResult.echec(_message(e));
    } catch (e) {
      debugPrint('MYOVIA DELETE ERROR: $e');
      return AuthResult.echec(
          'Suppression impossible. Vérifiez votre connexion et réessayez.');
    }
  }

  static const _reconnexionRequise =
      'Par sécurité, déconnectez-vous puis reconnectez-vous avant de supprimer votre compte.';

  // ── Profil ────────────────────────────────────────────────────────────

  Future<Utilisateur> _chargerProfil(
    String uid, {
    String fallbackEmail = '',
  }) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();

      if (doc.exists) {
        return Utilisateur.fromMap(
          doc.data() ?? const {},
          uid: uid,
        );
      }
    } catch (e) {
      debugPrint('MYOVIA PROFILE WARNING: $e');
    }

    // Fallback to Firebase Authentication information.
    debugPrint('MYOVIA: Using fallback user profile.');

    return Utilisateur(
      uid: uid,
      nom: _auth.currentUser?.displayName?.trim().isNotEmpty == true
          ? _auth.currentUser!.displayName!.trim()
          : 'Utilisateur',
      email: fallbackEmail,
    );
  }

  Future<void> cloturerSuivi(String uid, String suiviId,
      {required bool resolu}) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('recovery_plans')
        .doc(suiviId)
        .update({'resolu': resolu});
  }

  String _message(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Adresse e-mail invalide.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-mail ou mot de passe incorrect.';
      case 'email-already-in-use':
        return 'Un compte existe déjà avec cet e-mail.';
      case 'weak-password':
        return 'Mot de passe trop faible (8 caractères minimum).';
      case 'too-many-requests':
        return 'Trop de tentatives. Réessayez dans quelques minutes.';
      case 'requires-recent-login':
        return _reconnexionRequise;
      case 'network-request-failed':
        return 'Réseau indisponible. Réessayez plus tard.';
      default:
        return 'Erreur d’authentification (${e.code}).';
    }
  }
}
