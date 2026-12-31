import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/constants/myovia_colors.dart';
import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/services/ai_service.dart';
import '../../../shared/widgets/bottom_bar.dart';
import '../../../shared/widgets/common.dart';

/// Traitement du jour — Jour X sur N, Bilan du jour (Mauvais / Moyen / Bon),
/// et Routine du jour générée par l'IA et sauvegardée dans Firebase.
class TraitementDuJourScreen extends ConsumerStatefulWidget {
  final String suiviId;

  const TraitementDuJourScreen({super.key, required this.suiviId});

  @override
  ConsumerState<TraitementDuJourScreen> createState() =>
      _TraitementDuJourScreenState();
}

class _TraitementDuJourScreenState
    extends ConsumerState<TraitementDuJourScreen> {
  Bilan _bilan = Bilan.moyen;
  final Set<String> _faits = {};
  bool _enregistre = false;
  bool _chargementIA = false;
  List<Exercice>? _routineIA;

  /// Un seul bilan par jour calendaire. Mettre a false pour la demonstration
  /// en soutenance (avancer plusieurs jours d'un coup).
  static const bool _unBilanParJour = true;
  bool _dejaFaitAujourdhui = false;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final repo = ref.read(repositoryProvider);
    final jours = await repo.joursDuSuivi(widget.suiviId);
    final suivis = await repo.suivis();
    Suivi? s;
    for (final x in suivis) {
      if (x.id == widget.suiviId) s = x;
    }
    if (!mounted || s == null) return;

    // Le bilan du jour precedent a-t-il ete enregistre aujourd'hui ?
    final veille = jours[s.jourActuel - 1]?.enregistreLe;
    final now = DateTime.now();
    if (veille != null &&
        veille.year == now.year &&
        veille.month == now.month &&
        veille.day == now.day) {
      setState(() => _dejaFaitAujourdhui = true);
    }

    final j = jours[s.jourActuel];
    if (j != null) {
      setState(() {
        _bilan = j.bilan;
        _faits.addAll(j.exercicesFaits);
      });
    }

    // Une routine par jour : jour 1 = routine du diagnostic ; ensuite, si la
    // routine enregistree correspond a un jour precedent, on en demande une
    // nouvelle a l'IA (progressive, adaptee au jour x sur N) et on la sauvegarde.
    final diagRoutine = ref.read(diagnosticProvider).resultat?.routineJour1;
    final premierJourCouvert = s.jourActuel <= 1 &&
        (s.routine.isNotEmpty || (diagRoutine != null && diagRoutine.isNotEmpty));
    final routineAJour = s.routine.isNotEmpty && s.routinePourJour == s.jourActuel;
    if (!premierJourCouvert && !routineAJour) {
      setState(() => _chargementIA = true);
      try {
        final generated =
            await ref.read(aiServiceProvider).genererRoutinePourSuivi(s);
        if (!mounted) return;
        if (generated.isNotEmpty) {
          await repo.creerSuivi(
              s.copyWith(routine: generated, routinePourJour: s.jourActuel));
          ref.invalidate(suivisProvider);
        }
        setState(() {
          _routineIA = generated;
          _chargementIA = false;
        });
      } catch (_) {
        if (mounted) setState(() => _chargementIA = false);
      }
    }
  }

  Future<void> _validerJour(Suivi s) async {
    if (_enregistre) return;
    if (_unBilanParJour && _dejaFaitAujourdhui) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Le bilan d\'aujourd\'hui est déjà enregistré. Revenez demain pour le jour suivant.'),
      ));
      return;
    }
    setState(() => _enregistre = true);

    try {
      final jour = JourSuivi(
        jour: s.jourActuel,
        bilan: _bilan,
        exercicesFaits: _faits.toList(),
        enregistreLe: DateTime.now(),
      );
      await ref.read(repositoryProvider).majJourSuivi(widget.suiviId, jour);

      final termine = s.jourActuel >= s.dureeJours;
      if (!mounted) return;
      ref.invalidate(suivisProvider);

      if (termine) {
        context.push('/traitements/termine/${s.id}');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Jour ${s.jourActuel} enregistré — bravo !'),
        ));
        context.go(RouteNames.traitements);
      }
    } finally {
      if (mounted) setState(() => _enregistre = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final suivis = ref.watch(suivisProvider);
    final liste = suivis.value ?? const <Suivi>[];
    final index = liste.indexWhere((s) => s.id == widget.suiviId);

    final diagState = ref.watch(diagnosticProvider);
    final fallbackDiag = diagState.resultat?.diagnostic;

    final s = index >= 0
        ? liste[index]
        : (fallbackDiag != null
            ? Suivi(
                id: widget.suiviId,
                diagnosticId: fallbackDiag.id,
                zoneNom: fallbackDiag.zoneNom,
                titre: fallbackDiag.hypothese,
                jourActuel: 1,
                dureeJours: fallbackDiag.dureeEstimeeJours > 0
                    ? fallbackDiag.dureeEstimeeJours
                    : 7,
                creeLe: fallbackDiag.creeLe,
                routine: diagState.resultat?.routineJour1 ?? const [],
                conseils: fallbackDiag.traitementConseille,
              )
            : Suivi(
                id: widget.suiviId,
                diagnosticId: '',
                zoneNom: 'Zone ciblée',
                titre: 'Protocole personnalisé',
                jourActuel: 1,
                dureeJours: 7,
                creeLe: DateTime.now(),
              ));

    final List<Exercice> routine = _routineIA ??
        (s.routine.isNotEmpty
            ? s.routine
            : (diagState.resultat?.routineJour1 ?? const <Exercice>[]));

    return Scaffold(
      backgroundColor: MyoviaColors.creme,
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.only(
                left: MyoviaSpace.page,
                right: MyoviaSpace.page,
                top: 10,
                bottom: 110,
              ),
              children: [
                // Top Bar: < Muscle name
                Row(
                  children: [
                    const BoutonRetour(),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        s.zoneNom,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: MyoviaColors.midnight,
                        ),
                      ),
                    ),
                    const SizedBox(width: 44),
                  ],
                ),

                const SizedBox(height: 16),

                // ── Hero Card: Giant X · JOUR SUR N ──────────────────────
                Carte(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  child: Column(
                    children: [
                      Text(
                        '${s.jourActuel}',
                        style: const TextStyle(
                          fontSize: 56,
                          fontWeight: FontWeight.w900,
                          color: MyoviaColors.midnight,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'JOUR SUR ${s.dureeJours}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: MyoviaColors.texteSecondaire,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 18),
                      ProgressionJours(
                        dureeJours: s.dureeJours,
                        joursFaits: s.jourActuel,
                        hauteur: 8,
                      ),
                      const SizedBox(height: 8),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Début',
                              style: TextStyle(
                                fontSize: 11,
                                color: MyoviaColors.texteSecondaire,
                              ),
                            ),
                            Text(
                              'Objectif',
                              style: TextStyle(
                                fontSize: 11,
                                color: MyoviaColors.texteSecondaire,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ── Bilan du jour ─────────────────────────────────────────
                const Text(
                  'Bilan du jour',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: MyoviaColors.midnight,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Comment vous sentez-vous ?',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: MyoviaColors.texteSecondaire,
                  ),
                ),
                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: _carteEmotion(
                        bilan: Bilan.mauvais,
                        label: 'Mauvais',
                        icone: Icons.sentiment_dissatisfied_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _carteEmotion(
                        bilan: Bilan.moyen,
                        label: 'Moyen',
                        icone: Icons.sentiment_neutral_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _carteEmotion(
                        bilan: Bilan.bon,
                        label: 'Bon',
                        icone: Icons.sentiment_satisfied_alt_outlined,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ── Routine du jour (100% AI-generated) ───────────────────
                const Text(
                  'Routine personnalisée par l’IA',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: MyoviaColors.midnight,
                  ),
                ),
                const SizedBox(height: 12),

                if (_chargementIA)
                  const Carte(
                    padding: EdgeInsets.all(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.2, color: MyoviaColors.chair),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Génération de votre routine par Gemini...',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: MyoviaColors.midnight,
                          ),
                        ),
                      ],
                    ),
                  )
                else if (routine.isEmpty)
                  Carte(
                    padding: const EdgeInsets.all(18),
                    child: Text(
                      s.conseils.isNotEmpty
                          ? s.conseils.join('\n')
                          : 'Aucune routine générée pour ce protocole.',
                      style: const TextStyle(
                        fontSize: 13,
                        color: MyoviaColors.texteSecondaire,
                        height: 1.4,
                      ),
                    ),
                  )
                else
                  ...routine.map((ex) {
                    final titre = '${ex.nom} (${ex.dureeMin} min)';
                    final fait = _faits.contains(titre);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            if (fait) {
                              _faits.remove(titre);
                            } else {
                              _faits.add(titre);
                            }
                          });
                        },
                        borderRadius:
                            BorderRadius.circular(MyoviaSpace.carte),
                        child: Carte(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      titre,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: MyoviaColors.midnight,
                                        decoration: fait
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                    if (ex.detail.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        ex.detail,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: MyoviaColors.texteSecondaire,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: fait
                                      ? MyoviaColors.chair
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: fait
                                        ? MyoviaColors.chair
                                        : MyoviaColors.os,
                                    width: 2,
                                  ),
                                ),
                                child: fait
                                    ? const Icon(Icons.check,
                                        size: 16, color: MyoviaColors.blanc)
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),

                const SizedBox(height: 20),

                BoutonPrincipal(
                  'Enregistrer le bilan du jour',
                  chargement: _enregistre,
                  onPressed: () => _validerJour(s),
                ),

                const SizedBox(height: 20),
              ],
            ),

            // Floating bottom bar (Tab 1: Traitements active)
            const BarreInferieure(ongletActif: 1),
          ],
        ),
      ),
    );
  }

  Widget _carteEmotion({
    required Bilan bilan,
    required String label,
    required IconData icone,
  }) {
    final actif = _bilan == bilan;
    return InkWell(
      onTap: () => setState(() => _bilan = bilan),
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: actif ? MyoviaColors.chair : MyoviaColors.blanc,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: actif ? MyoviaColors.chair : MyoviaColors.os,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: actif
                  ? MyoviaColors.chair.withValues(alpha: 0.28)
                  : MyoviaColors.midnight.withValues(alpha: 0.03),
              blurRadius: actif ? 10 : 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              icone,
              size: 32,
              color: actif ? MyoviaColors.blanc : MyoviaColors.midnight,
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: actif ? FontWeight.w700 : FontWeight.w600,
                color: actif ? MyoviaColors.blanc : MyoviaColors.midnight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
