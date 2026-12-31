
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../services/repository.dart';
import '../../features/auth/screens/creer_compte_screen.dart';
import '../../features/auth/screens/intro_screen.dart';
import '../../features/auth/screens/connexion_screen.dart';
import '../../features/auth/screens/mot_de_passe_oublie_screen.dart';
import '../../features/auth/screens/nouveau_mot_de_passe_screen.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/dashboard/screens/accueil_screen.dart';
import '../../features/diagnosis/screens/diagnostic_ia_screen.dart';
import '../../features/diagnosis/screens/modele3d_screen.dart';
import '../../features/diagnosis/screens/resultat_screen.dart';
import '../../features/news/screens/actualites_screen.dart';
import '../../features/news/screens/detail_article_screen.dart';
import '../../features/profile/screens/aide_support_screen.dart';
import '../../features/profile/screens/confidentialite_screen.dart';
import '../../features/profile/screens/historique_medical_screen.dart';
import '../../features/profile/screens/informations_screen.dart';
import '../../features/profile/screens/modifier_infos_screen.dart';
import '../../features/profile/screens/modifier_mot_de_passe_screen.dart';
import '../../features/profile/screens/notifications_screen.dart';
import '../../features/profile/screens/politique_screen.dart';
import '../../features/profile/screens/profil_screen.dart';
import '../../features/treatments/screens/suivi_termine_screen.dart';
import '../../features/treatments/screens/traitements_screen.dart';
import '../../features/treatments/screens/traitement_du_jour_screen.dart';


/// Route names (single source of truth — design doc rule #1:
/// "Tous les chemins sont dans un seul fichier, routes.dart").
abstract class RouteNames {
  static const splash = '/';
  static const intro1 = '/intro/1';
  static const intro2 = '/intro/2';
  static const connexion = '/connexion';
  static const inscription = '/inscription';
  static const motDePasseOublie = '/mot-de-passe-oublie';
  static const nouveauMotDePasse = '/nouveau-mot-de-passe';
  static const accueil = '/accueil';
  static const modele3d = '/diagnostic/modele3d';
  static const diagnosticIa = '/diagnostic/ia';
  static const resultat = '/diagnostic/resultat';
  static const traitements = '/traitements';
  static const traitementDuJour = '/traitements/jour/:id';
  static const suiviTermine = '/traitements/termine/:id';
  static const actualites = '/actualites';
  static const detailArticle = '/actualites/:id';
  static const profil = '/profil';
  static const informations = '/profil/informations';
  static const modifierInfos = '/profil/informations/modifier';
  static const historiqueMedical = '/profil/historique';
  static const notifications = '/profil/notifications';
  static const confidentialite = '/profil/confidentialite';
  static const modifierMotDePasse = '/profil/confidentialite/mot-de-passe';
  static const politique = '/profil/politique';
  static const aideSupport = '/profil/aide';

}

GoRouter buildRouter(Ref ref) {
  final session = ref.watch(sessionProvider);

  return GoRouter(
    initialLocation: RouteNames.splash,
    redirect: (context, state) {
      final loading = session.isLoading && !session.hasValue;
      final connecte = session.value != null;
      final path = state.uri.path;

      final surSplash = path == RouteNames.splash;
      final surAuth = path == RouteNames.connexion ||
          path == RouteNames.inscription ||
          path == RouteNames.motDePasseOublie ||
          path == RouteNames.nouveauMotDePasse ||
          path.startsWith('/intro');

      // Splash waits for the session check, then routes (spec §12.1):
      // logged-in → Accueil, else → intro (first launch) / connexion.
      if (surSplash && !loading) {
        return connecte ? RouteNames.accueil : RouteNames.intro1;
      }
      // Never show auth screens to a signed-in user.
      if (connecte && surAuth) return RouteNames.accueil;
      // Live Firebase mode requires authentication. Local/offline mode is
      // intentionally guest-accessible after intro.
      final localMode = ref.read(repositoryProvider) is RepoOffline;
      if (!connecte && !localMode && !loading && !surAuth && !surSplash) {
        return RouteNames.connexion;
      }
      return null;
    },
    routes: [
      // ── Entrée ────────────────────────────────────────────────────────
      GoRoute(
        path: RouteNames.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteNames.intro1,
        builder: (_, __) => const IntroScreen(etape: 1),
      ),
      GoRoute(
        path: RouteNames.intro2,
        builder: (_, __) => const IntroScreen(etape: 2),
      ),
      GoRoute(
        path: RouteNames.connexion,
        builder: (_, __) => const ConnexionScreen(),
      ),
      GoRoute(
        path: RouteNames.inscription,
        builder: (_, __) => const CreerCompteScreen(),
      ),
      GoRoute(
        path: RouteNames.motDePasseOublie,
        builder: (_, __) => const MotDePasseOublieScreen(),
      ),
      GoRoute(
        path: RouteNames.nouveauMotDePasse,
        builder: (_, __) => const NouveauMotDePasseScreen(),
      ),

      // ── Diagnostic ────────────────────────────────────────────────────
      GoRoute(
        path: RouteNames.accueil,
        builder: (_, __) => const AccueilScreen(),
      ),
      GoRoute(
        path: RouteNames.modele3d,
        builder: (_, __) => const Modele3dScreen(),
      ),
      GoRoute(
        path: RouteNames.diagnosticIa,
        builder: (_, __) => const DiagnosticIaScreen(),
      ),
      GoRoute(
        path: RouteNames.resultat,
        builder: (_, __) => const ResultatScreen(),
      ),

      // ── Suivi ─────────────────────────────────────────────────────────
      GoRoute(
        path: RouteNames.traitements,
        builder: (_, __) => const TraitementsScreen(),
      ),
      GoRoute(
        path: '/traitements/jour',
        redirect: (_, __) => RouteNames.traitements,
      ),
      GoRoute(
        path: RouteNames.traitementDuJour,
        builder: (_, state) {
          final id = state.pathParameters['id'] ?? '';
          if (id.isEmpty) return const TraitementsScreen();
          return TraitementDuJourScreen(suiviId: id);
        },
      ),
      GoRoute(
        path: RouteNames.suiviTermine,
        builder: (_, state) => SuiviTermineScreen(
            suiviId: state.pathParameters['id'] ?? ''),
      ),

      // ── Actualités ────────────────────────────────────────────────────
      GoRoute(
        path: RouteNames.actualites,
        builder: (_, state) => ActualitesScreen(
          initialQuery: state.uri.queryParameters['q'] ?? '',
        ),
      ),
      GoRoute(
        path: RouteNames.detailArticle,
        builder: (_, state) => DetailArticleScreen(
            articleId: state.pathParameters['id'] ?? ''),
      ),

      // ── Profil ────────────────────────────────────────────────────────
      GoRoute(
        path: RouteNames.profil,
        builder: (_, __) => const ProfilScreen(),
      ),
      GoRoute(
        path: RouteNames.informations,
        builder: (_, __) => const InformationsScreen(),
      ),
      GoRoute(
        path: RouteNames.modifierInfos,
        builder: (_, __) => const ModifierInfosScreen(),
      ),
      GoRoute(
        path: RouteNames.historiqueMedical,
        builder: (_, __) => const HistoriqueMedicalScreen(),
      ),
      GoRoute(
        path: RouteNames.notifications,
        builder: (_, __) => const NotificationsScreen(),
      ),
      GoRoute(
        path: RouteNames.confidentialite,
        builder: (_, __) => const ConfidentialiteScreen(),
      ),
      GoRoute(
        path: RouteNames.modifierMotDePasse,
        builder: (_, __) => const ModifierMotDePasseScreen(),
      ),
      GoRoute(
        path: RouteNames.politique,
        builder: (_, __) => const PolitiqueScreen(),
      ),
      GoRoute(
        path: RouteNames.aideSupport,
        builder: (_, __) => const AideSupportScreen(),
      ),
    ],
  );
}
