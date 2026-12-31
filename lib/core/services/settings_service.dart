import 'package:shared_preferences/shared_preferences.dart';

/// App settings persisted in shared_preferences (design doc §3.1:
/// "Réglages (rappels, IA) → shared_preferences").
class SettingsService {
  static const _kConsentIA = 'settings.consentIA';
  static const _kBilanQuotidien = 'settings.rappelBilan';
  static const _kRappelExercices = 'settings.rappelExercices';
  static const _kRappelRdv = 'settings.rappelRdv';
  static const _kArticlesReco = 'settings.articlesRecommandes';
  static const _kSeSouvenir = 'settings.seSouvenir';
  static const _kFavoris = 'settings.favorisArticles';

  SharedPreferences? _sp;

  /// Identifiant de l'utilisateur connecte : chaque compte a ses propres
  /// reglages sur un meme telephone. Vide = reglages communs (hors connexion).
  String utilisateur = '';

  String _k(String base) => utilisateur.isEmpty ? base : '$base.$utilisateur';

  /// Lit d'abord le reglage de l'utilisateur, puis l'ancien reglage commun
  /// au telephone (avant cette version), puis la valeur par defaut.
  bool _lire(String base, bool defaut) =>
      _prefs.getBool(_k(base)) ?? _prefs.getBool(base) ?? defaut;

  /// Synchronous wiring when prefs were already loaded in main().
  void initWith(SharedPreferences sp) {
    _sp ??= sp;
  }

  SharedPreferences get _prefs => _sp!;

  bool get consentementIA => _lire(_kConsentIA, true);
  Future<void> setConsentementIA(bool v) => _prefs.setBool(_k(_kConsentIA), v);

  bool get rappelBilan => _lire(_kBilanQuotidien, true);
  Future<void> setRappelBilan(bool v) =>
      _prefs.setBool(_k(_kBilanQuotidien), v);

  bool get rappelExercices => _lire(_kRappelExercices, true);
  Future<void> setRappelExercices(bool v) =>
      _prefs.setBool(_k(_kRappelExercices), v);

  bool get rappelRdv => _lire(_kRappelRdv, false);
  Future<void> setRappelRdv(bool v) => _prefs.setBool(_k(_kRappelRdv), v);

  bool get articlesRecommandes => _lire(_kArticlesReco, true);
  Future<void> setArticlesRecommandes(bool v) =>
      _prefs.setBool(_k(_kArticlesReco), v);

  Future<void> setSeSouvenirDeMoi(bool v) => _prefs.setBool(_kSeSouvenir, v);

  // ── Favoris articles ─────────────────────────────────────────────────

  Set<String> get favoris =>
      (_prefs.getStringList(_k(_kFavoris)) ?? _prefs.getStringList(_kFavoris))
          ?.toSet() ??
      <String>{};

  Future<void> toggleFavori(String id) async {
    final f = favoris.toSet();
    if (!f.remove(id)) f.add(id);
    await _prefs.setStringList(_k(_kFavoris), f.toList());
  }
}
