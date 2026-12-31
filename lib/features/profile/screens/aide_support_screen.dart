import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/myovia_colors.dart';
import '../../../shared/widgets/common.dart';

/// Aide et support — Carte d'urgence médicale Allo SAMU 141 et Questions fréquentes (design doc §2.4).
class AideSupportScreen extends StatelessWidget {
  const AideSupportScreen({super.key});

  static const _faq = [
    (
      'Comment est calculé mon diagnostic IA ?',
      'L\'IA s\'appuie sur la zone que vous avez touchée sur le modèle 3D et sur vos réponses aux questions. Le résultat est une orientation, pas un diagnostic médical.',
    ),
    (
      'Que faire si la douleur augmente pendant un exercice ?',
      'Interrompez immédiatement l\'exercice en cours. La rééducation doit rester indolore. Vous pouvez noter cette réaction dans votre bilan du jour.',
    ),
    (
      'Mon protocole peut-il être prolongé ?',
      'La durée est estimée par l\'IA selon la gravité. À la fin du suivi, vous pouvez indiquer que vous avez encore mal pour relancer une évaluation, ou consulter un professionnel de santé.',
    ),
    (
      'Puis-je utiliser Myovia hors-ligne ?',
      'En partie : les suivis déjà chargés restent consultables sans connexion. Le diagnostic par IA et la synchronisation de vos données demandent une connexion Internet.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyoviaColors.creme,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page, vertical: 12),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: const BoutonRetour(),
            ),
            const SizedBox(height: 16),

            const Text(
              'Aide et support',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: MyoviaColors.midnight,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Comment pouvons-nous vous aider ?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: MyoviaColors.midnight,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Une question ? Écrivez-nous ou consultez la FAQ.',
              style: TextStyle(
                fontSize: 13,
                color: MyoviaColors.texteSecondaire,
              ),
            ),
            const SizedBox(height: 20),

            // ── Carte d'urgence médicale ──────────────────────────────
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: MyoviaColors.chairClair,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: MyoviaColors.chair.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        '✱ ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: MyoviaColors.chairProfonde,
                        ),
                      ),
                      const Text(
                        'Urgence médicale ?',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: MyoviaColors.chairProfonde,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'En cas d\'urgence, appelez immédiatement Allo SAMU 141. Myovia ne remplace pas les services d\'urgence.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: MyoviaColors.chairProfonde.withValues(alpha: 0.9),
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 40,
                    child: OutlinedButton.icon(
                      onPressed: () => launchUrl(Uri.parse('tel:141')),
                      icon: const Icon(Icons.call_rounded, size: 16, color: MyoviaColors.chairProfonde),
                      label: const Text(
                        'Appeler le 141',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: MyoviaColors.chairProfonde,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: MyoviaColors.chairProfonde, width: 1),
                        shape: const StadiumBorder(),
                        backgroundColor: MyoviaColors.blanc,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Section: Questions fréquentes ─────────────────────────
            const Text(
              'Questions fréquentes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: MyoviaColors.midnight,
              ),
            ),
            const SizedBox(height: 12),

            Carte(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Column(
                children: _faq.map((e) {
                  return Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      title: Text(
                        e.$1,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: MyoviaColors.midnight,
                        ),
                      ),
                      iconColor: MyoviaColors.chair,
                      collapsedIconColor: MyoviaColors.texteSecondaire,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 14, right: 14, bottom: 16),
                          child: Text(
                            e.$2,
                            style: TextStyle(
                              fontSize: 13,
                              color: MyoviaColors.texteSecondaire,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
