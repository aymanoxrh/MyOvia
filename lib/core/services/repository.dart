import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

/// Single data contract used by every screen. Two implementations:
///  - RepoFirebase  : live Firestore/Firebase Auth (master spec §3)
///  - RepoOffline   : SharedPreferences-backed local store, so the whole
///    app is usable before Firebase credentials are configured.
/// Swap point: main.dart / repositoryProvider (one line).
abstract class MyoviaRepository {
  // Auth / session
  Future<AuthOutcome> connexion(String email, String motDePasse);
  Future<AuthOutcome> inscription({
    required String nom,
    required String email,
    required String motDePasse,
    required DateTime? dateNaissance,
    String telephone = '',
  });
  Future<void> deconnexion();
  Future<bool> reinitialiserMotDePasse(String email);
  Future<bool> changerMotDePasse({
    String? actuel,
    required String nouveau,
  });
  /// Renvoie null si le compte a ete supprime, sinon le message d'erreur.
  Future<String?> supprimerCompte();
  Stream<Utilisateur?> get session;
  Future<Utilisateur?> utilisateurActuel();
  Future<void> majProfil(Utilisateur u);

  // Clinical data
  Future<Diagnostic> ajouterDiagnostic(Diagnostic d);
  Future<List<Diagnostic>> diagnostics();
  Future<Suivi> creerSuivi(Suivi s);
  Future<List<Suivi>> suivis();
  Future<void> majJourSuivi(String suiviId, JourSuivi jour);
  Future<void> cloturerSuivi(String suiviId, {required bool resolu});
  Future<Map<int, JourSuivi>> joursDuSuivi(String suiviId);

  // Articles
  Future<List<Article>> articles();
}

/// Auth outcome shared by both repos (mirrors AuthResult, repo-level).
class AuthOutcome {
  final bool ok;
  final String? erreur;
  final String? message;
  final Utilisateur? utilisateur;

  const AuthOutcome._(this.ok, this.erreur, this.message, this.utilisateur);
  factory AuthOutcome.succes(Utilisateur? u, {String? message}) =>
      AuthOutcome._(true, null, message, u);
  factory AuthOutcome.echec(String e) => AuthOutcome._(false, e, null, null);
}

/// ─────────────────────────────────────────────────────────────────────────
/// Offline implementation. Data model in SharedPreferences:
///   users.<key(email)>           → profile map (demo account preseeded)
///   session.email                → current session
///   data.<uid>.diagnostics       → JSON list
///   data.<uid>.suivis            → JSON list
///   data.<uid>.jours.<suiviId>   → JSON map day→JourSuivi
///   articles                     → loaded from assets/data/articles.json
/// ─────────────────────────────────────────────────────────────────────────
class RepoOffline implements MyoviaRepository {
  final SharedPreferences _sp;
  final List<Article> _articles;

  final StreamController<Utilisateur?> _sessionCtrl =
      StreamController<Utilisateur?>.broadcast();

  RepoOffline(this._sp, this._articles);

  // ── helpers ───────────────────────────────────────────────────────────

  String get _uid => _sp.getString('session.email') ?? '';

  String _k(String base) => 'data.$_uid.$base';

  Utilisateur? _userFrom(String email) {
    final raw = _sp.getString('users.${email.toLowerCase()}');
    if (raw == null) return null;
    return Utilisateur.fromMap(
      (jsonDecode(raw) as Map).cast<String, dynamic>(),
      uid: email.toLowerCase(),
    );
  }

  void _push(Utilisateur? u) => _sessionCtrl.add(u);

  // ── auth ──────────────────────────────────────────────────────────────

  @override
  Future<AuthOutcome> connexion(String email, String motDePasse) async {
    final key = email.toLowerCase().trim();
    final raw = _sp.getString('users.$key');
    if (raw == null) {
      return AuthOutcome.echec('E-mail ou mot de passe incorrect.');
    }
    final map = (jsonDecode(raw) as Map).cast<String, dynamic>();
    if (map['motDePasse'] != motDePasse) {
      return AuthOutcome.echec('E-mail ou mot de passe incorrect.');
    }
    final u = Utilisateur.fromMap(map, uid: key);
    await _sp.setString('session.email', key);
    _push(u);
    return AuthOutcome.succes(u);
  }

  @override
  Future<AuthOutcome> inscription({
    required String nom,
    required String email,
    required String motDePasse,
    required DateTime? dateNaissance,
    String telephone = '',
  }) async {
    final key = email.toLowerCase().trim();
    if (_sp.getString('users.$key') != null) {
      return AuthOutcome.echec('Un compte existe déjà avec cet e-mail.');
    }
    final u = Utilisateur(
      uid: key,
      nom: nom,
      email: key,
      telephone: telephone.trim(),
      dateNaissance: dateNaissance,
    );
    final map = u.toMap()..['motDePasse'] = motDePasse;
    await _sp.setString('users.$key', jsonEncode(map));
    await _sp.setString('session.email', key);
    _push(u);
    return AuthOutcome.succes(u);
  }

  @override
  Future<void> deconnexion() async {
    await _sp.remove('session.email');
    _push(null);
  }

  @override
  Future<bool> reinitialiserMotDePasse(String email) async {
    final key = email.toLowerCase().trim();
    return _sp.getString('users.$key') != null;
  }

  @override
  Future<bool> changerMotDePasse({
    String? actuel,
    required String nouveau,
  }) async {
    final raw = _sp.getString('users.$_uid');
    if (raw == null) return true;
    final map = (jsonDecode(raw) as Map).cast<String, dynamic>();
    if (actuel != null && map['motDePasse'] != actuel) return false;
    map['motDePasse'] = nouveau;
    await _sp.setString('users.$_uid', jsonEncode(map));
    return true;
  }

  @override
  Future<String?> supprimerCompte() async {
    final keys = _sp.getKeys().where((k) => k.startsWith('data.$_uid') ||
        k == 'users.$_uid' ||
        k == 'session.email').toList();
    for (final k in keys) {
      await _sp.remove(k);
    }
    _push(null);
    return null;
  }

  @override
  Stream<Utilisateur?> get session async* {
    // Broadcast streams drop events emitted before a listener subscribes.
    // Yield the persisted session first so splash routing always resolves.
    yield await utilisateurActuel();
    yield* _sessionCtrl.stream;
  }

  @override
  Future<Utilisateur?> utilisateurActuel() async {
    final email = _sp.getString('session.email');
    return email == null ? null : _userFrom(email);
  }

  @override
  Future<void> majProfil(Utilisateur u) async {
    final raw = _sp.getString('users.${u.uid.toLowerCase()}');
    final map = raw == null
        ? <String, dynamic>{}
        : (jsonDecode(raw) as Map).cast<String, dynamic>();
    map.addAll(u.toMap());
    await _sp.setString('users.${u.uid.toLowerCase()}', jsonEncode(map));
    _push(u);
  }

  // ── clinical data ─────────────────────────────────────────────────────

  @override
  Future<Diagnostic> ajouterDiagnostic(Diagnostic d) async {
    final list = diagnosticsSync();
    final stored = Diagnostic.fromMap(d.toMap(), id: d.id);
    list.insert(0, stored);
    await _sp.setString(_k('diagnostics'), jsonEncode(
        list.map((e) => e.toMap()).toList()));
    return stored;
  }

  List<Diagnostic> diagnosticsSync() {
    final raw = _sp.getString(_k('diagnostics'));
    if (raw == null) return [];
    return ((jsonDecode(raw) as List))
        .map((e) =>
            Diagnostic.fromMap((e as Map).cast<String, dynamic>()))
        .toList();
  }

  @override
  Future<List<Diagnostic>> diagnostics() async => diagnosticsSync();

  List<Suivi> _suivisSync() {
    final raw = _sp.getString(_k('suivis'));
    if (raw == null) return [];
    return ((jsonDecode(raw) as List))
        .map((e) => Suivi.fromMap((e as Map).cast<String, dynamic>()))
        .toList();
  }

  @override
  Future<Suivi> creerSuivi(Suivi s) async {
    final list = _suivisSync();
    list.insert(0, s);
    await _sp.setString(
        _k('suivis'), jsonEncode(list.map((e) => e.toMap()).toList()));
    return s;
  }

  @override
  Future<List<Suivi>> suivis() async => _suivisSync();

  @override
  Future<void> majJourSuivi(String suiviId, JourSuivi jour) async {
    final key = _k('jours.$suiviId');
    final raw = _sp.getString(key);
    final map = raw == null
        ? <String, dynamic>{}
        : (jsonDecode(raw) as Map).cast<String, dynamic>();
    map['${jour.jour}'] = jour.toMap();
    await _sp.setString(key, jsonEncode(map));

    final list = _suivisSync();
    final i = list.indexWhere((s) => s.id == suiviId);
    if (i >= 0) {
      final s = list[i];
      // Validate day X → the plan advances to day X+1 (never backwards when
      // editing an earlier day); the last validated day routes the UI to
      // « Suivi terminé ».
      final prochain = jour.jour + 1 > s.jourActuel ? jour.jour + 1 : s.jourActuel;
      list[i] = Suivi(
        id: s.id,
        diagnosticId: s.diagnosticId,
        zoneNom: s.zoneNom,
        titre: s.titre,
        dureeJours: s.dureeJours,
        jourActuel: prochain,
        resolu: s.resolu,
        creeLe: s.creeLe,
      );
      await _sp.setString(
          _k('suivis'), jsonEncode(list.map((e) => e.toMap()).toList()));
    }
  }

  @override
  Future<void> cloturerSuivi(String suiviId, {required bool resolu}) async {
    final list = _suivisSync();
    final i = list.indexWhere((s) => s.id == suiviId);
    if (i >= 0) {
      final s = list[i];
      list[i] = Suivi(
        id: s.id,
        diagnosticId: s.diagnosticId,
        zoneNom: s.zoneNom,
        titre: s.titre,
        dureeJours: s.dureeJours,
        jourActuel: s.jourActuel,
        resolu: resolu,
        creeLe: s.creeLe,
      );
      await _sp.setString(
          _k('suivis'), jsonEncode(list.map((e) => e.toMap()).toList()));
    }
  }

  @override
  Future<Map<int, JourSuivi>> joursDuSuivi(String suiviId) async {
    final raw = _sp.getString(_k('jours.$suiviId'));
    if (raw == null) return {};
    final map = (jsonDecode(raw) as Map).cast<String, dynamic>();
    return map.map((k, v) => MapEntry(
        int.parse(k), JourSuivi.fromMap((v as Map).cast<String, dynamic>())));
  }

  @override
  Future<List<Article>> articles() async => _articles;
}
