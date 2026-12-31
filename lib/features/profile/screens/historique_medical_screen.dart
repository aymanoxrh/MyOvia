import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/constants/myovia_colors.dart';
import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../shared/widgets/common.dart';

/// Historique médical — Blessures et suivis (En cours, Résolu), « + Ajouter une blessure » (design doc §2.4).
class HistoriqueMedicalScreen extends ConsumerWidget {
  const HistoriqueMedicalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suivis = ref.watch(suivisProvider);
    final diagnostics = ref.watch(diagnosticsProvider);
    final listeSuivis = suivis.value ?? const <Suivi>[];
    final listeDiagnostics = diagnostics.value ?? const <Diagnostic>[];
    // Pendant le chargement on affiche un indicateur, pas "Aucune blessure".
    final bool chargement = suivis.isLoading || diagnostics.isLoading;
    final bool toutEstVide =
        !chargement && listeSuivis.isEmpty && listeDiagnostics.isEmpty;

    return Scaffold(
      backgroundColor: MyoviaColors.creme,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page, vertical: 12),
              child: Row(
                children: [
                  const BoutonRetour(),
                  const SizedBox(width: 14),
                  const Text(
                    'Historique médical',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: MyoviaColors.midnight,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page, vertical: 12),
                children: [
                  if (chargement && listeSuivis.isEmpty && listeDiagnostics.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(
                        child: CircularProgressIndicator(color: MyoviaColors.chair),
                      ),
                    ),
                  if (toutEstVide) ...[
                    Carte(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: const BoxDecoration(
                              color: MyoviaColors.chairClair,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.history_rounded,
                                color: MyoviaColors.chair, size: 28),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Aucune blessure enregistrée',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: MyoviaColors.midnight,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Votre historique est entièrement vierge. Toutes vos évaluations et suivis cliniques apparaîtront ici.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: MyoviaColors.texteSecondaire,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    // ── 1. Protocoles & Suivis en cours / terminés ───────────
                    if (listeSuivis.isNotEmpty) ...[
                      const Text(
                        'Protocoles de traitement',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: MyoviaColors.midnight,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...listeSuivis.map((s) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _carteBlessure(
                              contexte: context,
                              categorie: !s.resolu ? 'Traitement actif' : 'Historique terminé',
                              statut: !s.resolu ? 'Jour ${s.jourActuel}/${s.dureeJours}' : 'Résolu',
                              estEnCours: !s.resolu,
                              titre: s.titre,
                              zone: s.zoneNom,
                              onTap: s.id.isNotEmpty
                                  ? () => context.push(!s.resolu
                                      ? '/traitements/jour/${s.id}'
                                      : '/traitements/termine/${s.id}')
                                  : null,
                            ),
                          )),
                      const SizedBox(height: 16),
                    ],

                    // ── 2. Évaluations cliniques & Diagnostics IA ───────────
                    if (listeDiagnostics.isNotEmpty) ...[
                      const Text(
                        'Évaluations cliniques & Diagnostics IA',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: MyoviaColors.midnight,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...listeDiagnostics.map((d) {
                        final estRisque = d.consultationRequise || d.dureeEstimeeJours == 0;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _carteBlessure(
                            contexte: context,
                            categorie: estRisque ? 'Consultation médicale' : 'Évaluation Myovia IA',
                            statut: estRisque ? 'Avis médical requis' : d.stade.label,
                            estEnCours: !estRisque,
                            titre: d.hypothese,
                            zone: '${d.zoneNom} · Intensité ${d.symptomes.intensite}/10',
                            onTap: null,
                          ),
                        );
                      }),
                    ],
                  ],

                  const SizedBox(height: 24),
                ],
              ),
            ),

            // Bottom CTA button: + Ajouter une blessure
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page, vertical: 16),
              child: BoutonSecondaire(
                '+ Ajouter une blessure',
                onPressed: () => context.push(RouteNames.modele3d),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _carteBlessure({
    required BuildContext contexte,
    required String categorie,
    required String statut,
    required bool estEnCours,
    required String titre,
    required String zone,
    required VoidCallback? onTap,
  }) {
    return Carte(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                categorie,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: MyoviaColors.texteSecondaire,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: estEnCours ? MyoviaColors.chairClair : MyoviaColors.duskClair,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  statut,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: estEnCours ? MyoviaColors.chairProfonde : MyoviaColors.midnight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            titre,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: MyoviaColors.midnight,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            zone,
            style: TextStyle(
              fontSize: 12,
              color: MyoviaColors.texteSecondaire,
            ),
          ),
        ],
      ),
    );
  }
}
