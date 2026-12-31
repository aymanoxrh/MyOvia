import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/models/models.dart';
import '../core/services/ai_service.dart';
import '../core/services/settings_service.dart';
import '../core/services/repository.dart';

final sharedPrefsProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('overridden in main.dart');
});

final settingsServiceProvider = Provider<SettingsService>((ref) {
  final s = SettingsService();
  s.initWith(ref.watch(sharedPrefsProvider));
  return s;
});

final repositoryProvider = Provider<MyoviaRepository>((ref) {
  throw UnimplementedError('overridden in main.dart');
});

final sessionProvider = StreamProvider<Utilisateur?>((ref) {
  return ref.watch(repositoryProvider).session;
});

final utilisateurProvider = FutureProvider<Utilisateur?>((ref) async {
  final session = await ref.watch(sessionProvider.future);
  return session;
});

class DiagnosticEnCours {
  final ZoneCorps? zone;
  final Symptomes symptomes;
  final List<ChatMessage> messages;
  final bool entretienTermine;
  final ResultatIA? resultat;
  final bool chargement;

  const DiagnosticEnCours({
    this.zone,
    this.symptomes = const Symptomes(),
    this.messages = const [],
    this.entretienTermine = false,
    this.resultat,
    this.chargement = false,
  });

  DiagnosticEnCours copyWith({
    ZoneCorps? zone,
    Symptomes? symptomes,
    List<ChatMessage>? messages,
    bool? entretienTermine,
    ResultatIA? resultat,
    bool? chargement,
    bool clearResultat = false,
    bool clearZone = false,
  }) =>
      DiagnosticEnCours(
        zone: clearZone ? null : (zone ?? this.zone),
        symptomes: symptomes ?? this.symptomes,
        messages: messages ?? this.messages,
        entretienTermine: entretienTermine ?? this.entretienTermine,
        resultat: clearResultat ? null : (resultat ?? this.resultat),
        chargement: chargement ?? this.chargement,
      );
}

class DiagnosticController extends StateNotifier<DiagnosticEnCours> {
  final AiService _ai;
  final MyoviaRepository _repo;
  final Ref _ref;

  DiagnosticController(this._ai, this._repo, this._ref)
      : super(const DiagnosticEnCours());

  void setZone(ZoneCorps z) {
    state = state.copyWith(zone: z, clearResultat: true);
  }

  void clearZone() {
    state = state.copyWith(clearZone: true, clearResultat: true);
  }

  void setSymptomes(Symptomes s) {
    state = state.copyWith(symptomes: s, clearResultat: true);
  }

  void reset() {
    state = const DiagnosticEnCours();
  }

  /// Starts the AI interview ("Diagnostic IA" screen).
  Future<void> demarrerEntretien() async {
    final zone = state.zone;
    if (zone == null) return;
    state = state.copyWith(chargement: true);
    try {
      final first =
          await _ai.demarrerEntretien(zone: zone, symptomes: state.symptomes);
      state = state.copyWith(
        messages: [first],
        chargement: false,
      );
    } catch (_) {
      state = state.copyWith(chargement: false);
      rethrow;
    }
  }

  Future<void> repondre(
    String reponse, {
    bool ajouterMessageUtilisateur = true,
  }) async {
    final msgs = ajouterMessageUtilisateur
        ? [...state.messages, ChatMessage(fromAI: false, text: reponse)]
        : state.messages;
    state = state.copyWith(messages: msgs, chargement: true);
    try {
      final next = await _ai.repondre(reponse).timeout(
            const Duration(seconds: 25),
          );
      if (next == null) {
        state = state.copyWith(chargement: false, entretienTermine: true);
      } else {
        state = state.copyWith(messages: [...msgs, next], chargement: false);
      }
    } catch (_) {
      state = state.copyWith(chargement: false);
      rethrow;
    }
  }

  Future<ResultatIA> conclure() async {
    state = state.copyWith(chargement: true);
    try {
      final res = await _ai.conclure().timeout(
            const Duration(seconds: 25),
          );
      final savedDiag = await _repo.ajouterDiagnostic(res.diagnostic);
      _ref.invalidate(diagnosticsProvider);
      final updatedRes =
          ResultatIA(diagnostic: savedDiag, routineJour1: res.routineJour1);
      state = state.copyWith(resultat: updatedRes, chargement: false);
      return updatedRes;
    } catch (_) {
      state = state.copyWith(chargement: false);
      rethrow;
    }
  }

  Future<String> demarrerSuivi() async {
    final res = state.resultat;
    if (res == null) throw StateError('No result to persist');
    final diagnostic = res.diagnostic;
    final diagId = diagnostic.id.isNotEmpty
        ? diagnostic.id
        : 'diag-${DateTime.now().millisecondsSinceEpoch}';
    final suiviId = 'suivi-$diagId';
    final suivi = Suivi(
      id: suiviId,
      diagnosticId: diagId,
      zoneNom: diagnostic.zoneNom,
      titre: diagnostic.hypothese,
      dureeJours:
          diagnostic.dureeEstimeeJours > 0 ? diagnostic.dureeEstimeeJours : 7,
      jourActuel: 1,
      creeLe: DateTime.now(),
      routine: res.routineJour1,
      conseils: diagnostic.traitementConseille,
    );
    final created = await _repo.creerSuivi(suivi);
    _ref.invalidate(suivisProvider);
    _ref.invalidate(diagnosticsProvider);
    return created.id.isNotEmpty ? created.id : suiviId;
  }
}

final diagnosticProvider =
    StateNotifierProvider<DiagnosticController, DiagnosticEnCours>((ref) {
  return DiagnosticController(
    ref.watch(aiServiceProvider),
    ref.watch(repositoryProvider),
    ref,
  );
});

final suivisProvider = FutureProvider<List<Suivi>>((ref) async {
  final repo = ref.watch(repositoryProvider);
  final u = await ref.watch(utilisateurProvider.future);
  if (u == null) return const [];
  return repo.suivis();
});

final diagnosticsProvider = FutureProvider<List<Diagnostic>>((ref) async {
  final repo = ref.watch(repositoryProvider);
  final u = await ref.watch(utilisateurProvider.future);
  if (u == null) return const [];
  return repo.diagnostics();
});

final articlesProvider = FutureProvider<List<Article>>((ref) async {
  final repo = ref.watch(repositoryProvider);
  final local = await repo.articles();
  if (local.isNotEmpty) return local;
  final raw = await rootBundle.loadString('assets/data/articles.json');
  final list = (jsonDecode(raw) as List)
      .map((e) => Article.fromMap((e as Map).cast<String, dynamic>()))
      .toList();
  return list;
});

final favorisProvider =
    StateNotifierProvider<FavorisController, Set<String>>((ref) {
  return FavorisController(ref.watch(settingsServiceProvider));
});

class FavorisController extends StateNotifier<Set<String>> {
  final SettingsService _settings;
  FavorisController(this._settings) : super(_settings.favoris);

  Future<void> toggle(String id) async {
    await _settings.toggleFavori(id);
    state = _settings.favoris;
  }
}

final notificationsSettingsProvider =
    StateNotifierProvider<NotificationsSettingsController, Map<String, bool>>(
        (ref) {
  final s = ref.watch(settingsServiceProvider);
  return NotificationsSettingsController(s)..hydrate();
});

class NotificationsSettingsController extends StateNotifier<Map<String, bool>> {
  final SettingsService _settings;
  NotificationsSettingsController(this._settings) : super(const {});

  void hydrate() {
    state = {
      'bilan': _settings.rappelBilan,
      'exercices': _settings.rappelExercices,
      'rdv': _settings.rappelRdv,
      'articles': _settings.articlesRecommandes,
      'consentIA': _settings.consentementIA,
    };
  }

  Future<void> set(String key, bool v) async {
    switch (key) {
      case 'bilan':
        await _settings.setRappelBilan(v);
        break;
      case 'exercices':
        await _settings.setRappelExercices(v);
        break;
      case 'rdv':
        await _settings.setRappelRdv(v);
        break;
      case 'articles':
        await _settings.setArticlesRecommandes(v);
        break;
      case 'consentIA':
        await _settings.setConsentementIA(v);
        break;
      default:
        return;
    }
    hydrate();
  }
}

final iaDisponibleProvider = Provider<bool>((ref) {
  final s = ref.watch(notificationsSettingsProvider);
  return s['consentIA'] ?? true;
});

final actualitesRechercheProvider = StateProvider<String>((ref) => '');
