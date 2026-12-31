import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/myovia_colors.dart';
import '../../core/router/routes.dart';

class BarreInferieure extends StatelessWidget {
  final int ongletActif;

  const BarreInferieure({super.key, required this.ongletActif});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12, left: 16, right: 16),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: MyoviaColors.blanc,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: MyoviaColors.os, width: 1),
            boxShadow: [
              BoxShadow(
                color: MyoviaColors.midnight.withValues(alpha: 0.08),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _onglet(
                context,
                index: 0,
                iconeInactive: Icons.home_outlined,
                iconeActive: Icons.home_rounded,
                label: 'Accueil',
                route: RouteNames.accueil,
              ),
              _onglet(
                context,
                index: 1,
                iconeInactive: Icons.description_outlined,
                iconeActive: Icons.description_rounded,
                label: 'Traitements',
                route: RouteNames.traitements,
              ),
              _centre3D(context),
              _onglet(
                context,
                index: 2,
                iconeInactive: Icons.newspaper_outlined,
                iconeActive: Icons.newspaper_rounded,
                label: 'Actualités',
                route: RouteNames.actualites,
              ),
              _onglet(
                context,
                index: 3,
                iconeInactive: Icons.person_outline_rounded,
                iconeActive: Icons.person_rounded,
                label: 'Profil',
                route: RouteNames.profil,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _onglet(
    BuildContext context, {
    required int index,
    required IconData iconeInactive,
    required IconData iconeActive,
    required String label,
    required String route,
  }) {
    final actif = ongletActif == index;
    return InkWell(
      onTap: () {
        if (!actif) {
          context.go(route);
        }
      },
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: actif ? MyoviaColors.chairClair : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              actif ? iconeActive : iconeInactive,
              size: 21,
              color: actif ? MyoviaColors.chair : MyoviaColors.texteSecondaire,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: actif ? FontWeight.w700 : FontWeight.w500,
                color:
                    actif ? MyoviaColors.chair : MyoviaColors.texteSecondaire,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _centre3D(BuildContext context) {
    return Tooltip(
      message: 'Modèle 3D',
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: () => context.go(RouteNames.modele3d),
          customBorder: const CircleBorder(),
          child: Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  MyoviaColors.chair,
                  MyoviaColors.chairProfonde,
                ],
              ),
              border: Border.all(color: MyoviaColors.creme, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: MyoviaColors.chair.withValues(alpha: 0.42),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.accessibility_new_rounded,
                  color: MyoviaColors.blanc,
                  size: 22,
                ),
                Text(
                  '3D',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w900,
                    color: MyoviaColors.blanc,
                    height: 1.05,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
