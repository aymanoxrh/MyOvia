import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/constants/myovia_colors.dart';
import '../../../core/router/routes.dart';
import '../../../shared/widgets/common.dart';

/// Confidentialité et sécurité — Mot de passe, accord pour l'IA, suppression du compte (design doc §2.4).
class ConfidentialiteScreen extends ConsumerWidget {
  const ConfidentialiteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reglages = ref.watch(notificationsSettingsProvider);
    final notifier = ref.read(notificationsSettingsProvider.notifier);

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
              'Confidentialité et sécurité',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: MyoviaColors.midnight,
              ),
            ),
            const SizedBox(height: 24),

            // ── Section 1: SÉCURITÉ ───────────────────────────────────
            const Text(
              'SÉCURITÉ',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: MyoviaColors.texteSecondaire,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 10),

            Carte(
              onTap: () => context.push(RouteNames.modifierMotDePasse),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Modifier le mot de passe',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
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
            const SizedBox(height: 24),

            // ── Section 2: DONNÉES ET IA ──────────────────────────────
            const Text(
              'DONNÉES ET IA',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: MyoviaColors.texteSecondaire,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 10),

            Carte(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Diagnostic personnalisé par IA',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: MyoviaColors.midnight,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Autoriser l\'analyse de vos symptômes par l\'IA.',
                          style: TextStyle(
                            fontSize: 12,
                            color: MyoviaColors.texteSecondaire,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Switch(
                    value: reglages['consentIA'] ?? true,
                    activeTrackColor: MyoviaColors.chair,
                    activeColor: MyoviaColors.blanc,
                    inactiveTrackColor: MyoviaColors.os,
                    inactiveThumbColor: MyoviaColors.blanc,
                    trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
                    onChanged: (v) => notifier.set('consentIA', v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Section 3: VOTRE COMPTE ───────────────────────────────
            const Text(
              'VOTRE COMPTE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: MyoviaColors.texteSecondaire,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 10),

            Carte(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'La suppression de votre compte efface définitivement toutes vos données.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: MyoviaColors.texteSecondaire,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 50,
                    child: OutlinedButton(
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (c) => AlertDialog(
                            backgroundColor: MyoviaColors.blanc,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            title: const Text('Supprimer mon compte ?'),
                            content: const Text(
                              'Cette action est irréversible : votre compte, vos diagnostics, vos suivis et vos bilans seront définitivement supprimés.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(c, false),
                                child: const Text('Annuler'),
                              ),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: MyoviaColors.erreur,
                                ),
                                onPressed: () => Navigator.pop(c, true),
                                child: const Text('Supprimer'),
                              ),
                            ],
                          ),
                        );
                        if (ok == true) {
                          final erreur =
                              await ref.read(repositoryProvider).supprimerCompte();
                          if (!context.mounted) return;
                          if (erreur != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(erreur)),
                            );
                            return;
                          }
                          context.go(RouteNames.connexion);
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: MyoviaColors.chairProfonde,
                        side: const BorderSide(color: MyoviaColors.chairProfonde, width: 1.2),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text(
                        'Supprimer mon compte',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Footer link: Politique de confidentialité
            Center(
              child: TextButton(
                onPressed: () => context.push(RouteNames.politique),
                child: const Text(
                  'Politique de confidentialité',
                  style: TextStyle(
                    color: MyoviaColors.midnight,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
