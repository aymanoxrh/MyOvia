import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/constants/myovia_colors.dart';
import '../../../shared/widgets/common.dart';

/// Notifications — 4 interrupteurs répartis en deux sections (design doc §2.4).
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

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
              'Notifications',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: MyoviaColors.midnight,
              ),
            ),
            const SizedBox(height: 24),

            // ── Section 1: RAPPELS DE SUIVI ───────────────────────────
            const Text(
              'RAPPELS DE SUIVI',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: MyoviaColors.texteSecondaire,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 10),

            Carte(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  _interrupteur(
                    titre: 'Bilan quotidien de douleur',
                    description: 'Un rappel chaque soir à 20 h pour noter votre douleur.',
                    valeur: reglages['bilan'] ?? true,
                    onChanged: (v) => notifier.set('bilan', v),
                  ),
                  Divider(color: MyoviaColors.os.withValues(alpha: 0.6), height: 1),
                  _interrupteur(
                    titre: 'Rappels des exercices',
                    description: 'Un rappel chaque jour à 18 h pour votre séance.',
                    valeur: reglages['exercices'] ?? true,
                    onChanged: (v) => notifier.set('exercices', v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Section 2: AUTRES ─────────────────────────────────────
            const Text(
              'AUTRES',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: MyoviaColors.texteSecondaire,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 10),

            Carte(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  _interrupteur(
                    titre: 'Rappels de rendez-vous',
                    description: 'Bientôt disponible : l\'ajout de rendez-vous n\'existe pas encore.',
                    valeur: reglages['rdv'] ?? false,
                    onChanged: (v) => notifier.set('rdv', v),
                  ),
                  Divider(color: MyoviaColors.os.withValues(alpha: 0.6), height: 1),
                  _interrupteur(
                    titre: 'Articles recommandés',
                    description: 'Un article de prévention chaque dimanche matin.',
                    valeur: reglages['articles'] ?? false,
                    onChanged: (v) => notifier.set('articles', v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Verification rapide (utile pour la demonstration)
            Center(
              child: TextButton.icon(
                onPressed: () async {
                  final ok = await NotificationService.instance.envoyerTest();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(ok
                        ? 'Notification de test envoyée.'
                        : 'Notifications indisponibles : autorisez-les dans les réglages du téléphone (Android uniquement).'),
                  ));
                },
                icon: const Icon(Icons.notifications_active_outlined,
                    color: MyoviaColors.chairProfonde),
                label: const Text(
                  'Envoyer une notification de test',
                  style: TextStyle(color: MyoviaColors.chairProfonde),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _interrupteur({
    required String titre,
    required String description,
    required bool valeur,
    required void Function(bool) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titre,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: MyoviaColors.midnight,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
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
            value: valeur,
            activeTrackColor: MyoviaColors.chair,
            activeColor: MyoviaColors.blanc,
            inactiveTrackColor: MyoviaColors.os,
            inactiveThumbColor: MyoviaColors.blanc,
            trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
