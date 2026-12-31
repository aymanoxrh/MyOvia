import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import 'firebase_service.dart';
import 'repository.dart';

/// Live Firebase implementation of [MyoviaRepository] (master spec §3)
/// with offline-first local cache synchronization.
/// Collections: /users/{uid}, injury_assessments, recovery_plans,
/// daily_sessions, /articles.
class RepoFirebase implements MyoviaRepository {
  final FirebaseService _fb;
  final SharedPreferences? _prefs;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final StreamController<Utilisateur?> _sessionCtrl =
      StreamController<Utilisateur?>.broadcast();
  StreamSubscription<User?>? _sub;

  RepoFirebase(this._fb, [this._prefs]) {
    _sub = _fb.authChanges.listen((user) async {
      if (user == null) {
        _sessionCtrl.add(null);
      } else {
        _sessionCtrl.add(await utilisateurActuel());
      }
    });
  }

  // ── Local cache helpers (guarantees data persistence across restarts) ─────

  String _cacheKey(String base) => 'myovia_cache.${_uid.isEmpty ? "guest" : _uid}.$base';

  void _saveLocalDiagnostics(List<Diagnostic> list) {
    final p = _prefs;
    if (p == null) return;
    try {
      final jsonStr = jsonEncode(list.map((d) => d.toMap()).toList());
      p.setString(_cacheKey('diagnostics'), jsonStr);
    } catch (_) {}
  }

  List<Diagnostic> _getLocalDiagnostics() {
    final p = _prefs;
    if (p == null) return const [];
    final raw = p.getString(_cacheKey('diagnostics'));
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw) as List;
      return decoded.map((e) => Diagnostic.fromMap((e as Map).cast<String, dynamic>())).toList();
    } catch (_) {
      return const [];
    }
  }

  void _saveLocalSuivis(List<Suivi> list) {
    final p = _prefs;
    if (p == null) return;
    try {
      final jsonStr = jsonEncode(list.map((s) => s.toMap()).toList());
      p.setString(_cacheKey('suivis'), jsonStr);
    } catch (_) {}
  }

  List<Suivi> _getLocalSuivis() {
    final p = _prefs;
    if (p == null) return const [];
    final raw = p.getString(_cacheKey('suivis'));
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw) as List;
      return decoded.map((e) => Suivi.fromMap((e as Map).cast<String, dynamic>())).toList();
    } catch (_) {
      return const [];
    }
  }

  void _saveLocalJourSuivi(String suiviId, JourSuivi jour) {
    final p = _prefs;
    if (p == null) return;
    try {
      final key = _cacheKey('jours.$suiviId.${jour.jour}');
      p.setString(key, jsonEncode(jour.toMap()));
    } catch (_) {}
  }

  Map<int, JourSuivi> _getLocalJoursSuivi(String suiviId) {
    final p = _prefs;
    if (p == null) return const {};
    final out = <int, JourSuivi>{};
    final prefix = _cacheKey('jours.$suiviId.');
    try {
      for (final k in p.getKeys()) {
        if (k.startsWith(prefix)) {
          final jStr = k.substring(prefix.length);
          final j = int.tryParse(jStr);
          final raw = p.getString(k);
          if (j != null && raw != null) {
            out[j] = JourSuivi.fromMap((jsonDecode(raw) as Map).cast<String, dynamic>());
          }
        }
      }
    } catch (_) {}
    return out;
  }

  void _saveLocalProfile(Utilisateur u) {
    final p = _prefs;
    if (p == null) return;
    try {
      p.setString('myovia_cache.${u.uid}.profile', jsonEncode(u.toMap()));
    } catch (_) {}
  }

  Utilisateur? _getLocalProfile(String uid) {
    final p = _prefs;
    if (p == null || uid.isEmpty) return null;
    final raw = p.getString('myovia_cache.$uid.profile');
    if (raw == null) return null;
    try {
      return Utilisateur.fromMap(
        (jsonDecode(raw) as Map).cast<String, dynamic>(),
        uid: uid,
      );
    } catch (_) {
      return null;
    }
  }

  Utilisateur _fromUser(User u, Map<String, dynamic>? data) => Utilisateur(
        uid: u.uid,
        nom: (data?['nom'] ?? u.displayName ?? 'Utilisateur') as String,
        email: (data?['email'] ?? u.email ?? '') as String,
        telephone: (data?['telephone'] ?? u.phoneNumber ?? '') as String,
        dateNaissance: DateTime.tryParse((data?['dateNaissance'] ?? '') as String),
        consentementIA: (data?['consentementIA'] ?? true) as bool,
      );

  @override
  Future<AuthOutcome> connexion(String email, String motDePasse) async {
    final r = await _fb.connexion(email: email, motDePasse: motDePasse);
    return r.ok
        ? AuthOutcome.succes(r.utilisateur)
        : AuthOutcome.echec(r.erreur ?? 'Connexion impossible.');
  }

  @override
  Future<AuthOutcome> inscription({
    required String nom,
    required String email,
    required String motDePasse,
    required DateTime? dateNaissance,
    String telephone = '',
  }) async {
    final r = await _fb.inscription(
      nom: nom,
      email: email,
      motDePasse: motDePasse,
      dateNaissance: dateNaissance,
      telephone: telephone,
    );
    if (r.ok && r.utilisateur != null) {
      _saveLocalProfile(r.utilisateur!);
      _sessionCtrl.add(r.utilisateur);
    }
    return r.ok
        ? AuthOutcome.succes(r.utilisateur)
        : AuthOutcome.echec(r.erreur ?? 'Création du compte impossible.');
  }

  @override
  Future<void> deconnexion() => _fb.deconnexion();

  @override
  Future<bool> reinitialiserMotDePasse(String email) async {
    final r = await _fb.reinitialiserMotDePasse(email);
    return r.ok;
  }

  @override
  Future<bool> changerMotDePasse({
    String? actuel,
    required String nouveau,
  }) async {
    // Sans le mot de passe actuel, Firebase ne peut rien changer :
    // on ne doit donc pas renvoyer "succes".
    if (actuel == null || actuel.isEmpty) return false;
    final r = await _fb.changerMotDePasse(actuel: actuel, nouveau: nouveau);
    return r.ok;
  }

  @override
  Future<String?> supprimerCompte() async {
    final uid = _uid;
    final r = await _fb.supprimerCompte();
    if (!r.ok) return r.erreur ?? 'Suppression impossible.';
    _viderCacheLocal(uid);
    _sessionCtrl.add(null);
    return null;
  }

  /// Efface les donnees de sante gardees en cache sur le telephone.
  void _viderCacheLocal(String uid) {
    final p = _prefs;
    if (p == null || uid.isEmpty) return;
    final cles =
        p.getKeys().where((k) => k.startsWith('myovia_cache.$uid.')).toList();
    for (final k in cles) {
      p.remove(k);
    }
  }

  @override
  Stream<Utilisateur?> get session async* {
    // Resolve the initial auth state for splash routing, then stream changes.
    yield await utilisateurActuel();
    yield* _sessionCtrl.stream;
  }

  @override
  Future<Utilisateur?> utilisateurActuel() async {
    final user = _auth.currentUser;

    if (user == null) return null;

    try {
      final doc = await _db
          .collection('users')
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 6));

      if (doc.exists && doc.data() != null) {
        final u = _fromUser(user, doc.data());
        _saveLocalProfile(u);
        return u;
      }
    } catch (e) {
      debugPrint('[FirebaseRepo] utilisateurActuel notice: $e');
    }

    return _getLocalProfile(user.uid) ?? _fromUser(user, null);
  }

  @override
  Future<void> majProfil(Utilisateur u) async {
    _saveLocalProfile(u);
    _sessionCtrl.add(u);
    try {
      await _db
          .collection('users')
          .doc(u.uid)
          .set(u.toMap(), SetOptions(merge: true))
          .timeout(const Duration(seconds: 8));
    } catch (e) {
      debugPrint('[FirebaseRepo] majProfil Firestore error: $e');
    }
    try {
      await _auth.currentUser?.updateDisplayName(u.nom);
    } catch (_) {}
  }

  // ── Clinical Data ─────────────────────────────────────────────────────────

  String get _uid => _auth.currentUser?.uid ?? '';

  @override
  Future<Diagnostic> ajouterDiagnostic(Diagnostic d) async {
    final uid = _uid;
    final docId = d.id.isNotEmpty ? d.id : 'diag-${DateTime.now().millisecondsSinceEpoch}';
    final saved = Diagnostic.fromMap(d.toMap(), id: docId);

    // Save directly to Firebase Cloud Firestore
    if (uid.isNotEmpty) {
      try {
        final map = saved.toMap();
        final userDoc = _db.collection('users').doc(uid);
        // (l'ancienne copie dans 'injury_history' est supprimee : collection
        // refusee par firestore.rules et doublon d'injury_assessments)
        await userDoc
            .collection('injury_assessments')
            .doc(docId)
            .set(map, SetOptions(merge: true));
      } catch (e) {
        debugPrint('[FirebaseRepo] ajouterDiagnostic error: $e');
      }
    }

    // Keep local cache synced as safety mirror
    final locals = _getLocalDiagnostics();
    final updated = [saved, ...locals.where((x) => x.id != docId)];
    _saveLocalDiagnostics(updated);

    return saved;
  }

  @override
  Future<List<Diagnostic>> diagnostics() async {
    final uid = _uid;

    // Primary source of truth: Cloud Firestore
    if (uid.isNotEmpty) {
      try {
        final userDoc = _db.collection('users').doc(uid);
        final snap = await userDoc.collection('injury_assessments').get();
        final list = snap.docs
            .map((d) => Diagnostic.fromMap(d.data(), id: d.id))
            .toList();

        if (list.isNotEmpty) {
          list.sort((a, b) => b.creeLe.compareTo(a.creeLe));
          _saveLocalDiagnostics(list);
          return list;
        }
      } catch (e) {
        debugPrint('[FirebaseRepo] diagnostics load error: $e');
      }
    }

    return _getLocalDiagnostics();
  }

  @override
  Future<Suivi> creerSuivi(Suivi s) async {
    final uid = _uid;
    final docId =
        s.id.isNotEmpty ? s.id : 'suivi-${DateTime.now().millisecondsSinceEpoch}';
    final saved = s.copyWith(id: docId);

    // Primary source of truth: Cloud Firestore
    if (uid.isNotEmpty) {
      try {
        await _db
            .collection('users')
            .doc(uid)
            .collection('recovery_plans')
            .doc(docId)
            .set(saved.toMap(), SetOptions(merge: true));
      } catch (e) {
        debugPrint('[FirebaseRepo] creerSuivi error: $e');
      }
    }

    final locals = _getLocalSuivis();
    final updated = [saved, ...locals.where((x) => x.id != docId)];
    _saveLocalSuivis(updated);

    return saved;
  }

  @override
  Future<List<Suivi>> suivis() async {
    final uid = _uid;

    // Primary source of truth: Cloud Firestore
    if (uid.isNotEmpty) {
      try {
        final snap = await _db
            .collection('users')
            .doc(uid)
            .collection('recovery_plans')
            .get();
        final list =
            snap.docs.map((d) => Suivi.fromMap(d.data(), id: d.id)).toList();
        if (list.isNotEmpty) {
          list.sort((a, b) => b.creeLe.compareTo(a.creeLe));
          _saveLocalSuivis(list);
          return list;
        }
      } catch (e) {
        debugPrint('[FirebaseRepo] suivis load error: $e');
      }
    }

    return _getLocalSuivis();
  }

  @override
  Future<void> majJourSuivi(String suiviId, JourSuivi jour) async {
    final uid = _uid;

    // Primary source of truth: Cloud Firestore
    if (uid.isNotEmpty && suiviId.isNotEmpty) {
      try {
        final user = _db.collection('users').doc(uid);
        await user
            .collection('daily_sessions')
            .doc('$suiviId-j${jour.jour}')
            .set(jour.toMap(), SetOptions(merge: true));
        final planRef = user.collection('recovery_plans').doc(suiviId);
        final snapshot = await planRef.get();
        final data = snapshot.data();
        final current = (data?['jourActuel'] as num?)?.toInt() ?? 1;
        final duree = (data?['dureeJours'] as num?)?.toInt();
        if (jour.jour >= current) {
          var suivant = jour.jour + 1;
          if (duree != null && suivant > duree) suivant = duree;
          await planRef.update({'jourActuel': suivant});
        }
      } catch (e) {
        debugPrint('[FirebaseRepo] majJourSuivi error: $e');
      }
    }

    _saveLocalJourSuivi(suiviId, jour);
    final localSuivis = _getLocalSuivis();
    final idx = localSuivis.indexWhere((s) => s.id == suiviId);
    if (idx != -1) {
      final current = localSuivis[idx];
      if (jour.jour >= current.jourActuel) {
        localSuivis[idx] = current.copyWith(jourActuel: jour.jour + 1);
        _saveLocalSuivis(localSuivis);
      }
    }
  }

  @override
  Future<void> cloturerSuivi(String suiviId, {required bool resolu}) async {
    if (_uid.isNotEmpty && suiviId.isNotEmpty) {
      try {
        await _fb.cloturerSuivi(_uid, suiviId, resolu: resolu);
      } catch (e) {
        debugPrint('[FirebaseRepo] cloturerSuivi error: $e');
      }
    }
    final localSuivis = _getLocalSuivis();
    final idx = localSuivis.indexWhere((s) => s.id == suiviId);
    if (idx != -1) {
      localSuivis[idx] = localSuivis[idx].copyWith(resolu: resolu);
      _saveLocalSuivis(localSuivis);
    }
  }

  @override
  Future<Map<int, JourSuivi>> joursDuSuivi(String suiviId) async {
    final uid = _uid;

    // Primary source of truth: Cloud Firestore
    if (uid.isNotEmpty) {
      try {
        final snap = await _db
            .collection('users')
            .doc(uid)
            .collection('daily_sessions')
            .get();
        final out = <int, JourSuivi>{};
        final prefix = '$suiviId-j';
        for (final d in snap.docs) {
          if (!d.id.startsWith(prefix)) continue;
          final j = int.tryParse(d.id.substring(prefix.length));
          if (j != null) out[j] = JourSuivi.fromMap(d.data());
        }
        if (out.isNotEmpty) return out;
      } catch (e) {
        // Fallback
      }
    }

    return _getLocalJoursSuivi(suiviId);
  }

  @override
  Future<List<Article>> articles() async {
    try {
      final snap = await _db.collection('articles').get().timeout(const Duration(seconds: 2));
      return snap.docs.map((d) => Article.fromMap(d.data())).toList();
    } catch (_) {
      return const [];
    }
  }

  void dispose() {
    _sub?.cancel();
    _sessionCtrl.close();
  }
}
