import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/constants/myovia_colors.dart';
import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../shared/widgets/bottom_bar.dart';
import '../../../shared/widgets/common.dart';

/// Traitements — Les suivis actifs avec la progression sur N jours (durée estimée par l'IA) (design doc §2.3).
class TraitementsScreen extends ConsumerWidget {
  const TraitementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suivis = ref.watch(suivisProvider);
    final liste = (suivis.value ?? const <Suivi>[])
        .where((s) => !s.resolu)
        .toList();

    return Scaffold(
      backgroundColor: MyoviaColors.creme,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page, vertical: 10),
                  child: Row(
                    children: [
                      const BoutonRetour(),
                      const SizedBox(width: 12),
                      const Text(
                        'Traitements',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: MyoviaColors.midnight,
                        ),
                      ),
                    ],
                  ),
                ),

                // Tab « Actifs »
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page, vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Actifs',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: MyoviaColors.chairProfonde,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 48,
                        height: 3,
                        decoration: BoxDecoration(
                          color: MyoviaColors.chair,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // List of active treatments
                Expanded(
                  child: RefreshIndicator(
                    color: MyoviaColors.chair,
                    onRefresh: () async => ref.invalidate(suivisProvider),
                    child: liste.isEmpty
                        ? ListView(
                            padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page),
                            children: [
                              const SizedBox(height: 30),
                              Carte(
                                padding: const EdgeInsets.all(28),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 60,
                                      height: 60,
                                      decoration: const BoxDecoration(
                                        color: MyoviaColors.chairClair,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.healing_outlined,
                                        color: MyoviaColors.chair,
                                        size: 32,
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    const Text(
                                      'Aucun traitement actif',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: MyoviaColors.midnight,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Identifiez votre douleur sur le modèle 3D pour obtenir un protocole de soins et une routine quotidienne personnalisée.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: MyoviaColors.texteSecondaire,
                                        height: 1.4,
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    _boutonNouveauSuivi(context),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 100),
                            ],
                          )
                        : ListView(
                            padding: const EdgeInsets.only(
                              left: MyoviaSpace.page,
                              right: MyoviaSpace.page,
                              bottom: 110,
                            ),
                            children: [
                              ...liste.map((s) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _suiviCard(
                                      context,
                                      titre: s.zoneNom,
                                      jour: s.jourActuel,
                                      duree: s.dureeJours,
                                      id: s.id,
                                    ),
                                  )),
                              const SizedBox(height: 12),
                              _boutonNouveauSuivi(context),
                            ],
                          ),
                  ),
                ),
              ],
            ),

            // Floating bottom bar (Tab 1: Traitements active)
            const BarreInferieure(ongletActif: 1),
          ],
        ),
      ),
    );
  }

  Widget _suiviCard(
    BuildContext context, {
    required String titre,
    required int jour,
    required int duree,
    required String? id,
  }) {
    return Carte(
      onTap: () {
        if (id != null && id.isNotEmpty) {
          context.push('/traitements/jour/$id');
        } else {
          context.go(RouteNames.modele3d);
        }
      },
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titre,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: MyoviaColors.midnight,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Jour $jour sur $duree',
            style: TextStyle(
              fontSize: 12,
              color: MyoviaColors.texteSecondaire,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),
          ProgressionJours(
            dureeJours: duree,
            joursFaits: jour,
            hauteur: 8,
          ),
        ],
      ),
    );
  }

  Widget _boutonNouveauSuivi(BuildContext context) {
    return SizedBox(
      height: MyoviaSpace.bouton,
      child: FilledButton.icon(
        onPressed: () => context.go(RouteNames.modele3d),
        icon: const Icon(Icons.add_rounded, size: 20),
        label: const Text(
          'Nouveau suivi',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: MyoviaColors.chair,
          shape: const StadiumBorder(),
          elevation: 2,
          shadowColor: MyoviaColors.chair.withValues(alpha: 0.35),
        ),
      ),
    );
  }
}
