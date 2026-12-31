import 'package:flutter/foundation.dart'
    show debugPrint, defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// Rappels locaux de Myovia (bilan du jour, exercices, articles).
///
/// Utilise flutter_local_notifications. Les rappels sont programmes sur le
/// telephone lui-meme : pas besoin de serveur ni de connexion Internet.
/// Sur le web et les autres plateformes, toutes les methodes ne font rien.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _pret = false;

  // Identifiants fixes : on peut ainsi annuler ou remplacer chaque rappel.
  static const int idBilan = 1;
  static const int idExercices = 2;
  static const int idArticles = 3;
  static const int idTest = 99;

  // Heures des rappels (heure locale du telephone).
  static const int heureBilan = 20; // 20h00 : bilan de la journee
  static const int heureExercices = 18; // 18h00 : seance d'exercices
  static const int heureArticles = 11; // dimanche 11h00 : article de la semaine

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'myovia_rappels',
      'Rappels Myovia',
      channelDescription: 'Rappels du bilan quotidien, des exercices et des articles',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  bool get _supporte =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> init() async {
    if (_pret || !_supporte) return;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      _pret = true;
    } catch (e) {
      debugPrint('[Notifications] init impossible : $e');
    }
  }

  /// Demande l'autorisation d'afficher des notifications (Android 13+).
  Future<bool> demanderPermission() async {
    if (!_supporte) return false;
    await init();
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final ok = await android?.requestNotificationsPermission();
      return ok == true;
    } catch (e) {
      debugPrint('[Notifications] permission : $e');
      return false;
    }
  }

  /// Programme ou annule chaque rappel selon les reglages de l'utilisateur.
  Future<void> appliquer({
    required bool bilan,
    required bool exercices,
    required bool articles,
  }) async {
    if (!_supporte) return;
    await init();
    if (!_pret) return;
    if (bilan || exercices || articles) await demanderPermission();

    await _programmer(
      actif: bilan,
      id: idBilan,
      titre: 'Bilan du jour',
      texte: 'Comment va votre douleur aujourd\'hui ? Enregistrez votre bilan dans Myovia.',
      quand: _prochain(heureBilan),
      repetition: DateTimeComponents.time,
    );
    await _programmer(
      actif: exercices,
      id: idExercices,
      titre: 'C\'est l\'heure de vos exercices',
      texte: 'Votre routine du jour vous attend. Arrêtez si la douleur augmente.',
      quand: _prochain(heureExercices),
      repetition: DateTimeComponents.time,
    );
    await _programmer(
      actif: articles,
      id: idArticles,
      titre: 'Article de la semaine',
      texte: 'Un nouveau conseil de prévention et de rééducation vous attend dans Actualités.',
      quand: _prochain(heureArticles, jourSemaine: DateTime.sunday),
      repetition: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  /// Notification immediate, pour verifier que tout fonctionne (demo).
  Future<bool> envoyerTest() async {
    if (!_supporte) return false;
    final ok = await demanderPermission();
    if (!ok) return false;
    await _plugin.show(
      id: idTest,
      title: 'Myovia',
      body: 'Les notifications fonctionnent. Vos rappels arriveront à l\'heure prévue.',
      notificationDetails: _details,
    );
    return true;
  }

  Future<void> _programmer({
    required bool actif,
    required int id,
    required String titre,
    required String texte,
    required tz.TZDateTime quand,
    required DateTimeComponents repetition,
  }) async {
    try {
      await _plugin.cancel(id: id);
      if (!actif) return;
      await _plugin.zonedSchedule(
        id: id,
        title: titre,
        body: texte,
        scheduledDate: quand,
        notificationDetails: _details,
        // "inexact" : pas besoin de la permission speciale d'alarme exacte.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: repetition,
      );
    } catch (e) {
      debugPrint('[Notifications] programmation $id : $e');
    }
  }

  /// Prochaine occurrence de [heure] (heure locale), convertie en UTC.
  /// Travailler en UTC evite d'ajouter un paquet pour detecter le fuseau.
  tz.TZDateTime _prochain(int heure, {int? jourSemaine}) {
    final now = DateTime.now();
    var t = DateTime(now.year, now.month, now.day, heure);
    if (jourSemaine != null) {
      while (t.weekday != jourSemaine) {
        t = t.add(const Duration(days: 1));
      }
    }
    if (!t.isAfter(now)) {
      t = t.add(Duration(days: jourSemaine != null ? 7 : 1));
    }
    return tz.TZDateTime.from(t.toUtc(), tz.UTC);
  }
}
