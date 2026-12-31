import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/constants/myovia_colors.dart';
import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../shared/widgets/bottom_bar.dart';
import '../../../shared/widgets/common.dart';

/// Profil — Le compte : avatar AM, nom Alex Mercer, 3 Traitements actifs,
/// 6 entrées de menu et bouton Se déconnecter (design doc §2.4).
class ProfilScreen extends ConsumerWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final utilisateur = ref.watch(utilisateurProvider).value;
    final suivis = ref.watch(suivisProvider);
    final listeSuivis = suivis.value ?? const <Suivi>[];
    final actifs = listeSuivis.where((s) => !s.resolu).length;

    final nomComplet = utilisateur?.nom.trim().isNotEmpty == true
        ? utilisateur!.nom.trim()
        : 'Utilisateur';

    final initiales = utilisateur?.initiales ?? 'MY';

    return Scaffold(
      backgroundColor: MyoviaColors.creme,
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.only(
                left: MyoviaSpace.page,
                right: MyoviaSpace.page,
                top: 14,
                bottom: 110,
              ),
              children: [
                // Centered Screen Title
                const Center(
                  child: Text(
                    'Profil',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: MyoviaColors.midnight,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Large Avatar AM
                Center(
                  child: Container(
                    width: 84,
                    height: 84,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: MyoviaColors.chair.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: MyoviaColors.chair.withValues(alpha: 0.35),
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      initiales,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: MyoviaColors.chairProfonde,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Name
                Center(
                  child: Text(
                    nomComplet,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: MyoviaColors.midnight,
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Traitements actifs card
                Carte(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Column(
                    children: [
                      Text(
                        '$actifs',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: MyoviaColors.chairProfonde,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        actifs > 1 ? 'Traitements actifs' : 'Traitement actif',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: MyoviaColors.texteSecondaire,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── Menu card (6 items) ──────────────────────────────────
                Carte(
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                  child: Column(
                    children: [
                      _ligneMenu(
                        context,
                        icone: Icons.person_outline_rounded,
                        titre: 'Informations personnelles',
                        route: RouteNames.informations,
                      ),
                      _separateur(),
                      _ligneMenu(
                        context,
                        icone: Icons.medical_services_outlined,
                        titre: 'Historique médical',
                        route: RouteNames.historiqueMedical,
                      ),
                      _separateur(),
                      _ligneMenu(
                        context,
                        icone: Icons.notifications_none_rounded,
                        titre: 'Notifications',
                        route: RouteNames.notifications,
                      ),
                      _separateur(),
                      _ligneMenu(
                        context,
                        icone: Icons.shield_outlined,
                        titre: 'Confidentialité et sécurité',
                        route: RouteNames.confidentialite,
                      ),
                      _separateur(),
                      _ligneMenu(
                        context,
                        icone: Icons.privacy_tip_outlined,
                        titre: 'Politique de confidentialité',
                        route: RouteNames.politique,
                      ),
                      _separateur(),
                      _ligneMenu(
                        context,
                        icone: Icons.help_outline_rounded,
                        titre: 'Aide et support',
                        route: RouteNames.aideSupport,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ── Se déconnecter Button ────────────────────────────────
                SizedBox(
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await ref.read(repositoryProvider).deconnexion();
                      if (context.mounted) context.go(RouteNames.connexion);
                    },
                    icon: const Icon(Icons.logout_rounded, size: 18, color: MyoviaColors.chairProfonde),
                    label: const Text(
                      'Se déconnecter',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: MyoviaColors.chairProfonde,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: MyoviaColors.chair.withValues(alpha: 0.08),
                      side: BorderSide(
                        color: MyoviaColors.chair.withValues(alpha: 0.35),
                        width: 1,
                      ),
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),

            // Floating bottom bar (Tab 3: Profil active)
            const BarreInferieure(ongletActif: 3),
          ],
        ),
      ),
    );
  }

  Widget _ligneMenu(
    BuildContext context, {
    required IconData icone,
    required String titre,
    required String route,
  }) {
    return InkWell(
      onTap: () => context.push(route),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: MyoviaColors.chairClair,
                shape: BoxShape.circle,
              ),
              child: Icon(icone, size: 18, color: MyoviaColors.chairProfonde),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                titre,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: MyoviaColors.midnight,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: MyoviaColors.os,
            ),
          ],
        ),
      ),
    );
  }

  Widget _separateur() {
    return Padding(
      padding: const EdgeInsets.only(left: 48, right: 12),
      child: Divider(color: MyoviaColors.os.withValues(alpha: 0.6), height: 1),
    );
  }
}
