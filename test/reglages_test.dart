import 'package:flutter_test/flutter_test.dart';
import 'package:myovia/core/services/settings_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tests des reglages (Personne 4) : chaque utilisateur a ses propres choix.
void main() {
  Future<SharedPreferences> prefs(Map<String, Object> initial) async {
    SharedPreferences.setMockInitialValues(initial);
    return SharedPreferences.getInstance();
  }

  test('les réglages sont séparés par utilisateur', () async {
    final sp = await prefs({});
    final a = SettingsService()
      ..initWith(sp)
      ..utilisateur = 'uid-a';
    await a.setConsentementIA(false);
    await a.setRappelBilan(false);

    final b = SettingsService()
      ..initWith(sp)
      ..utilisateur = 'uid-b';
    expect(a.consentementIA, isFalse);
    expect(a.rappelBilan, isFalse);
    expect(b.consentementIA, isTrue, reason: 'B garde la valeur par défaut');
    expect(b.rappelBilan, isTrue);
  });

  test('un ancien réglage commun au téléphone est repris', () async {
    final sp = await prefs({'settings.rappelExercices': false});
    final s = SettingsService()
      ..initWith(sp)
      ..utilisateur = 'uid-a';
    expect(s.rappelExercices, isFalse);
  });

  test('les favoris sont propres à chaque utilisateur', () async {
    final sp = await prefs({});
    final a = SettingsService()
      ..initWith(sp)
      ..utilisateur = 'uid-a';
    await a.toggleFavori('genou-lca-reeducation');
    final b = SettingsService()
      ..initWith(sp)
      ..utilisateur = 'uid-b';
    expect(a.favoris, contains('genou-lca-reeducation'));
    expect(b.favoris, isEmpty);
    await a.toggleFavori('genou-lca-reeducation');
    expect(a.favoris, isEmpty);
  });

  test('valeurs par défaut des rappels', () async {
    final sp = await prefs({});
    final s = SettingsService()..initWith(sp);
    expect(s.rappelBilan, isTrue);
    expect(s.rappelExercices, isTrue);
    expect(s.rappelRdv, isFalse);
  });
}
