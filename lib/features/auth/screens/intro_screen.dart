import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/myovia_colors.dart';
import '../../../core/router/routes.dart';
import '../../../shared/widgets/common.dart';

class IntroScreen extends StatelessWidget {
  final int etape; // 1 or 2

  const IntroScreen({super.key, required this.etape});

  @override
  Widget build(BuildContext context) {
    final isStep1 = etape == 1;

    return Scaffold(
      backgroundColor: MyoviaColors.creme,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: MyoviaColors.chair,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: !isStep1 ? MyoviaColors.chair : MyoviaColors.os,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (isStep1)
                Expanded(child: _buildStep1(context))
              else
                Expanded(child: _buildStep2(context)),
              BoutonPrincipal(
                'Suivant',
                onPressed: () {
                  if (isStep1) {
                    context.go('/intro/2');
                  } else {
                    context.go(RouteNames.connexion);
                  }
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep1(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Touchez où ça\nfait mal',
          style: MyoviaText.titreEcran(context).copyWith(height: 1.15),
        ),
        const SizedBox(height: 8),
        Text(
          'Sélectionnez la zone sur le corps 3D',
          style: MyoviaText.corps(context).copyWith(
            color: MyoviaColors.texteSecondaire,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 280,
                  height: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        MyoviaColors.chair.withValues(alpha: 0.18),
                        MyoviaColors.dusk.withValues(alpha: 0.08),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.asset(
                    'assets/images/human_3d_front.jpg',
                    height: 310,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.accessibility_new_rounded,
                      size: 260,
                      color: MyoviaColors.chair.withValues(alpha: 0.85),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 70,
                  left: 36,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: MyoviaColors.blanc,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: MyoviaColors.midnight, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  MyoviaColors.midnight.withValues(alpha: 0.2),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: MyoviaColors.midnight,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: MyoviaColors.midnight,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  MyoviaColors.midnight.withValues(alpha: 0.25),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Text(
                          'Tibialis_anterior_muscle ✓',
                          style: TextStyle(
                            color: MyoviaColors.blanc,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep2(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Carte(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: MyoviaColors.chairClair,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.auto_awesome_rounded,
                                  color: MyoviaColors.chair, size: 18),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Depuis quand ?',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                      color: MyoviaColors.midnight,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          color: MyoviaColors.succes,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Analyse temporelle',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: MyoviaColors.texteSecondaire,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              'IA Myovia',
                              style: TextStyle(
                                fontSize: 11,
                                color: MyoviaColors.texteSecondaire,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            _chipChoix('✓ Il y a 3 jours', actif: true),
                            const SizedBox(width: 8),
                            _chipChoix('Soudain', actif: false),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Carte(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: MyoviaColors.duskClair,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.show_chart_rounded,
                                  color: MyoviaColors.midnight, size: 18),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Quelle intensité ?',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                      color: MyoviaColors.midnight,
                                    ),
                                  ),
                                  Text(
                                    'Échelle de douleur ressentie',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: MyoviaColors.texteSecondaire,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: MyoviaColors.chairClair,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                '6 / 10',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: MyoviaColors.chairProfonde,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // 10 dash gauge
                        Row(
                          children: List.generate(10, (i) {
                            final active = i < 6;
                            return Expanded(
                              child: Container(
                                height: 8,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 2),
                                decoration: BoxDecoration(
                                  color: active
                                      ? MyoviaColors.chair
                                      : MyoviaColors.os,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Modérée',
                                style: TextStyle(
                                    fontSize: 10,
                                    color: MyoviaColors.texteSecondaire)),
                            const Text('Aiguë',
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: MyoviaColors.chairProfonde)),
                            Text('Sévère',
                                style: TextStyle(
                                    fontSize: 10,
                                    color: MyoviaColors.texteSecondaire)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Carte(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: MyoviaColors.chairClair,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.directions_walk_rounded,
                                  color: MyoviaColors.chair, size: 18),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Possibilité de mouvement',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                      color: MyoviaColors.midnight,
                                    ),
                                  ),
                                  Text(
                                    'Mobilité fonctionnelle',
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
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(child: _chipChoix('Oui', actif: false)),
                            const SizedBox(width: 10),
                            Expanded(
                                child: _chipChoix('✓ Avec difficulté',
                                    actif: true)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          "L'IA vous pose les bonnes questions",
          style: MyoviaText.titreEcran(context)
              .copyWith(fontSize: 22, height: 1.2),
        ),
        const SizedBox(height: 6),
        Text(
          'Quelques questions, puis un diagnostic.',
          style: MyoviaText.corps(context)
              .copyWith(color: MyoviaColors.texteSecondaire),
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _chipChoix(String label, {required bool actif}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: actif ? MyoviaColors.chairClair : MyoviaColors.blanc,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: actif ? MyoviaColors.chair : MyoviaColors.os,
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: actif ? FontWeight.w700 : FontWeight.w500,
          color: actif ? MyoviaColors.chairProfonde : MyoviaColors.midnight,
        ),
      ),
    );
  }
}
