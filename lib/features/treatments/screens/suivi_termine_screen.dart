import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/constants/myovia_colors.dart';
import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../shared/widgets/common.dart';

/// Suivi terminé — Bilan des N jours du suivi, avertissement médical et options « Marquer comme résolu » / « J'ai encore mal » (design doc §2.3).
class SuiviTermineScreen extends ConsumerStatefulWidget {
  final String suiviId;

  const SuiviTermineScreen({super.key, required this.suiviId});

  @override
  ConsumerState<SuiviTermineScreen> createState() =>
      _SuiviTermineScreenState();
}

class _SuiviTermineScreenState extends ConsumerState<SuiviTermineScreen> {
  Suivi? _suivi;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  // Nombre de jours Bon / Moyen / Mauvais, calcule depuis les bilans enregistres.
  Map<Bilan, int> _stats = const {};

  Future<void> _charger() async {
    final repo = ref.read(repositoryProvider);
    final suivis = await repo.suivis();
    final jours = await repo.joursDuSuivi(widget.suiviId);
    if (!mounted) return;
    final stats = {Bilan.bon: 0, Bilan.moyen: 0, Bilan.mauvais: 0};
    for (final j in jours.values) {
      stats[j.bilan] = (stats[j.bilan] ?? 0) + 1;
    }
    setState(() => _stats = stats);
    for (final x in suivis) {
      if (x.id == widget.suiviId) {
        setState(() => _suivi = x);
        break;
      }
    }
  }

  Future<void> _clore(bool resolu) async {
    await ref.read(repositoryProvider).cloturerSuivi(
          widget.suiviId,
          resolu: resolu,
        );
    ref.invalidate(suivisProvider);
    if (!mounted) return;
    if (resolu) {
      context.go(RouteNames.accueil);
    } else {
      context.go(RouteNames.modele3d);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _suivi;
    final zoneNom = s?.zoneNom ?? '';
    final totalBilans = _stats.values.fold<int>(0, (a, b) => a + b);
    String pct(Bilan b) => totalBilans == 0
        ? '0%'
        : '${((_stats[b] ?? 0) * 100 / totalBilans).round()}%';

    return Scaffold(
      backgroundColor: MyoviaColors.creme,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: const BoutonRetour(),
              ),

              const SizedBox(height: 24),

              // Title
              const Text(
                'Suivi terminé',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: MyoviaColors.midnight,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Vous avez terminé votre suivi de ${s?.dureeJours ?? 10} jours\npour le $zoneNom.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: MyoviaColors.texteSecondaire,
                  height: 1.35,
                ),
              ),

              const SizedBox(height: 28),

              // ── Card: Votre bilan · N sur N jours ───────────────────
              Carte(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Votre bilan',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: MyoviaColors.midnight,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: MyoviaColors.chairClair,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${s?.dureeJours ?? 10} sur ${s?.dureeJours ?? 10} jours',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: MyoviaColors.chairProfonde,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Progress dashes
                    ProgressionJours(
                      dureeJours: s?.dureeJours ?? 10,
                      joursFaits: s?.dureeJours ?? 10,
                      hauteur: 8,
                    ),

                    const SizedBox(height: 20),

                    // 3 Stat Boxes
                    Row(
                      children: [
                        Expanded(child: _boiteStat('${_stats[Bilan.bon] ?? 0}', 'jours Bon', pct(Bilan.bon))),
                        const SizedBox(width: 8),
                        Expanded(child: _boiteStat('${_stats[Bilan.moyen] ?? 0}', 'jours Moyen', pct(Bilan.moyen))),
                        const SizedBox(width: 8),
                        Expanded(child: _boiteStat('${_stats[Bilan.mauvais] ?? 0}', 'jours Mauvais', pct(Bilan.mauvais))),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // ── Medical Alert Card ────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: MyoviaColors.creme,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: MyoviaColors.os),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Si la douleur persiste, consultez un professionnel de santé.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: MyoviaColors.midnight,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ne remplace pas un avis médical.',
                      style: TextStyle(
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                        color: MyoviaColors.texteSecondaire,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // ── 2 Action Buttons ──────────────────────────────────────
              BoutonPrincipal(
                'Marquer comme résolu',
                avecFleche: false,
                onPressed: () => _clore(true),
              ),
              const SizedBox(height: 12),
              BoutonSecondaire(
                'J\'ai encore mal',
                onPressed: () => _clore(false),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _boiteStat(String nombre, String label, String pourcentage) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: MyoviaColors.creme.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: MyoviaColors.os),
      ),
      child: Column(
        children: [
          Text(
            nombre,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: MyoviaColors.midnight,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: MyoviaColors.midnight.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            pourcentage,
            style: TextStyle(
              fontSize: 10,
              color: MyoviaColors.texteSecondaire,
            ),
          ),
        ],
      ),
    );
  }
}
