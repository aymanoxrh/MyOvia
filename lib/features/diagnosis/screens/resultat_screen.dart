import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/providers.dart';
import '../../../core/constants/myovia_colors.dart';
import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../shared/widgets/common.dart';

// result screen dyal diagnostic: severite, duree, traitement, routine jour 1
class ResultatScreen extends ConsumerStatefulWidget {
  const ResultatScreen({super.key});

  @override
  ConsumerState<ResultatScreen> createState() => _ResultatScreenState();
}

class _ResultatScreenState extends ConsumerState<ResultatScreen> {
  bool _creation = false;

  Future<void> _demarrerSuivi() async {
    if (_creation) return;
    setState(() => _creation = true);
    try {
      final suiviId = await ref
          .read(diagnosticProvider.notifier)
          .demarrerSuivi()
          .timeout(
            const Duration(seconds: 4),
            onTimeout: () => 'suivi-${DateTime.now().millisecondsSinceEpoch}',
          );
      if (!mounted) return;
      setState(() => _creation = false);
      context.go('/traitements/jour/$suiviId');
    } catch (_) {
      if (mounted) {
        setState(() => _creation = false);
        final diag = ref.read(diagnosticProvider).resultat?.diagnostic;
        final id = diag != null && diag.id.isNotEmpty
            ? 'suivi-${diag.id}'
            : 'suivi-${DateTime.now().millisecondsSinceEpoch}';
        context.go('/traitements/jour/$id');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final etat = ref.watch(diagnosticProvider);
    final res = etat.resultat;
    if (res == null) {
      return Scaffold(
        backgroundColor: MyoviaColors.creme,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page, vertical: 12),
                child: Row(
                  children: [
                    const BoutonRetour(),
                    const SizedBox(width: 12),
                    Text('Résultat', style: MyoviaText.titreEcran(context)),
                  ],
                ),
              ),
              const Expanded(
                child: Vide(
                  icone: Icons.help_outline_rounded,
                  titre: 'Aucun résultat',
                  texte: 'Terminez d’abord l’entretien avec l’IA.',
                ),
              ),
            ],
          ),
        ),
      );
    }

    final d = res.diagnostic;
    final dureeJours = d.dureeEstimeeJours;
    final bool estRisque = d.consultationRequise || dureeJours == 0;

    return Scaffold(
      backgroundColor: MyoviaColors.creme,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar: < Hypothèse principale
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page, vertical: 10),
              child: Row(
                children: [
                  const BoutonRetour(),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Hypothèse principale',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: MyoviaColors.midnight,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page, vertical: 8),
                children: [
                  // Badge: ● Analyse neuromusculaire
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: MyoviaColors.chairClair,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: MyoviaColors.chair,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Analyse neuromusculaire',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: MyoviaColors.chairProfonde,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Diagnostic title
                  Text(
                    d.hypothese,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: MyoviaColors.midnight,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Résultat généré d\'après vos symptômes articulaires, votre mobilité fonctionnelle et vos seuils de douleur déclarés.',
                    style: TextStyle(
                      fontSize: 13,
                      color: MyoviaColors.texteSecondaire,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // severite (Stade 1 / 2 / 3)
                  Carte(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'NIVEAU DE SÉVÉRITÉ',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: MyoviaColors.midnight,
                                letterSpacing: 0.5,
                              ),
                            ),
                            Text(
                              d.stade == Stade.legere
                                  ? 'Stade 1'
                                  : (d.stade == Stade.moderee ? 'Stade 2' : 'Stade 3'),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: MyoviaColors.chairProfonde,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: MyoviaColors.creme,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: MyoviaColors.os),
                          ),
                          child: Row(
                            children: [
                              _stadePill('✓ Légère', actif: d.stade == Stade.legere),
                              _stadePill('Modérée', actif: d.stade == Stade.moderee),
                              _stadePill('Sévère', actif: d.stade == Stade.severe),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          d.stade == Stade.legere
                              ? 'Atteinte bénigne sans laxité mécanique majeure ni instabilité persistante.'
                              : (d.stade == Stade.moderee
                                  ? 'Lésion partielle avec limitation modérée de la mobilité fonctionnelle.'
                                  : 'Atteinte sévère nécessitant une décharge complète et un avis spécialisé.'),
                          style: TextStyle(
                            fontSize: 12,
                            color: MyoviaColors.midnight.withValues(alpha: 0.85),
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // duree estimée wla avis medical
                  Carte(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'PRONOSTIC FONCTIONNEL',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: MyoviaColors.midnight,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                estRisque ? 'Avis médical requis' : '$dureeJours jours',
                                style: TextStyle(
                                  fontSize: estRisque ? 18 : 22,
                                  fontWeight: FontWeight.w800,
                                  color: estRisque ? MyoviaColors.erreur : MyoviaColors.midnight,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                estRisque
                                    ? 'Risque clinique élevé : consultation indispensable avant toute rééducation.'
                                    : 'Durée estimée selon vos réponses pour une récupération optimale.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: MyoviaColors.texteSecondaire,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: estRisque ? MyoviaColors.erreur.withValues(alpha: 0.12) : MyoviaColors.chairClair,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            estRisque ? Icons.warning_amber_rounded : Icons.access_time_rounded,
                            color: estRisque ? MyoviaColors.erreur : MyoviaColors.chair,
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // conseils dyal traitement li generahom IA
                  Text(
                    estRisque ? 'Recommandations d\'urgence' : 'Traitement conseillé',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: MyoviaColors.midnight,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // loop 3la etapes dyal traitement mn result IA
                  if (d.traitementConseille.isNotEmpty)
                    ...d.traitementConseille.asMap().entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _etapeTraitement(
                          numero: '${entry.key + 1}',
                          titre: _extraireTitre(entry.value),
                          description: _extraireDescription(entry.value),
                        ),
                      );
                    })
                  else if (estRisque) ...[
                    _etapeTraitement(
                      numero: '1',
                      titre: 'Consultation médicale urgente',
                      description: 'Faites examiner la zone par un médecin avant toute sollicitation.',
                    ),
                  ],

                  // exercices dyal jour 1 (ila ma kanche risque)
                  if (!estRisque && res.routineJour1.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text(
                      'Programme de récupération – Jour 1',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: MyoviaColors.midnight,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...res.routineJour1.map((ex) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Carte(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: MyoviaColors.chairClair,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '${ex.dureeMin}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: MyoviaColors.chairProfonde,
                                    ),
                                  ),
                                  const Text(
                                    'min',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      color: MyoviaColors.chairProfonde,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ex.nom,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: MyoviaColors.midnight,
                                    ),
                                  ),
                                  if (ex.detail.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      ex.detail,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: MyoviaColors.texteSecondaire,
                                        height: 1.35,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),
                  ],

                  const SizedBox(height: 16),

                  // alert medical
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: estRisque ? MyoviaColors.erreur.withValues(alpha: 0.1) : MyoviaColors.chairClair,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: estRisque
                            ? MyoviaColors.erreur.withValues(alpha: 0.3)
                            : MyoviaColors.chair.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              estRisque ? Icons.report_problem_rounded : Icons.info_outline_rounded,
                              color: estRisque ? MyoviaColors.erreur : MyoviaColors.chairProfonde,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                estRisque
                                    ? 'ATTENTION RISQUE ÉLEVÉ : En raison des symptômes déclarés (impossibilité d\'appui ou douleur aiguë), aucun protocole d\'auto-traitement autonome n\'est délivré. Vous devez impérativement consulter un médecin.'
                                    : 'Consultez un médecin si la douleur est très forte ou si la zone gonfle rapidement. Ne remplace pas un avis médical.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: estRisque ? MyoviaColors.erreur : MyoviaColors.chairProfonde,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // CTA Buttons
                  if (estRisque) ...[
                    BoutonPrincipal(
                      'Appeler le SAMU (141)',
                      onPressed: () async {
                        final uri = Uri.parse('tel:141');
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    BoutonSecondaire(
                      'Retour à l\'accueil',
                      onPressed: () => context.go(RouteNames.accueil),
                    ),
                  ] else ...[
                    BoutonPrincipal(
                      'Démarrer le suivi de $dureeJours jours',
                      chargement: _creation,
                      onPressed: _demarrerSuivi,
                    ),
                  ],

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stadePill(String label, {required bool actif}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: actif ? MyoviaColors.chair : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: actif ? FontWeight.w700 : FontWeight.w500,
            color: actif ? MyoviaColors.blanc : MyoviaColors.midnight,
          ),
        ),
      ),
    );
  }

  Widget _etapeTraitement({
    required String numero,
    required String titre,
    required String description,
  }) {
    return Carte(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: MyoviaColors.chairClair,
              shape: BoxShape.circle,
            ),
            child: Text(
              numero,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: MyoviaColors.chairProfonde,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titre,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: MyoviaColors.midnight,
                  ),
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: MyoviaColors.texteSecondaire,
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // split "Titre : detail" ila kan separator bach y-ban n9i f card
  String _extraireTitre(String texte) {
    for (final sep in [' : ', ': ', ' — ', ' - ']) {
      final idx = texte.indexOf(sep);
      if (idx > 0 && idx < texte.length - 2) {
        return texte.substring(0, idx).trim();
      }
    }
    if (texte.length > 60) {
      return '${texte.substring(0, 57)}…';
    }
    return texte;
  }

  String _extraireDescription(String texte) {
    for (final sep in [' : ', ': ', ' — ', ' - ']) {
      final idx = texte.indexOf(sep);
      if (idx > 0 && idx < texte.length - 2) {
        return texte.substring(idx + sep.length).trim();
      }
    }
    return '';
  }
}
