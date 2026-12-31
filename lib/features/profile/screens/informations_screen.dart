import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../core/constants/myovia_colors.dart';
import '../../../core/router/routes.dart';
import '../../../shared/widgets/common.dart';

/// Informations personnelles — Avatar, ID patient, coordonnées de contact (design doc §2.4).
class InformationsScreen extends ConsumerWidget {
  const InformationsScreen({super.key});

  String _formatNaissance(DateTime? d) {
    if (d == null) return 'Non renseignée';
    try {
      return DateFormat('d MMMM yyyy', 'fr_FR').format(d);
    } catch (_) {
      return '${d.day.toString().padLeft(2, '0')} / ${d.month.toString().padLeft(2, '0')} / ${d.year}';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final utilisateur = ref.watch(utilisateurProvider).value;
    final nomComplet = utilisateur?.nom.trim().isNotEmpty == true
        ? utilisateur!.nom.trim()
        : 'Utilisateur';
    final email = utilisateur?.email.trim().isNotEmpty == true
        ? utilisateur!.email.trim()
        : 'Non renseigné';
    final telBrut = utilisateur?.telephone.trim() ?? '';
    final telephone = telBrut.isNotEmpty ? telBrut : 'Non renseigné';
    final dateNaissance = _formatNaissance(utilisateur?.dateNaissance);
    final idPatient = utilisateur?.idPatient.isNotEmpty == true
        ? utilisateur!.idPatient
        : '#MY-00000';

    final initiales = utilisateur?.initiales ?? 'MY';

    return Scaffold(
      backgroundColor: MyoviaColors.creme,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page, vertical: 12),
          children: [
            // Top Bar: < Back & Modifier button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const BoutonRetour(),
                InkWell(
                  onTap: () => context.push(RouteNames.modifierInfos),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: MyoviaColors.chairClair,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Modifier',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: MyoviaColors.chairProfonde,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            const Text(
              'Informations personnelles',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: MyoviaColors.midnight,
              ),
            ),
            const SizedBox(height: 20),

            // Card 1: Avatar, Name, Patient ID, Verified dossier badge
            Carte(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: MyoviaColors.chair.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: MyoviaColors.chair.withValues(alpha: 0.35),
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      initiales,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: MyoviaColors.chairProfonde,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    nomComplet,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: MyoviaColors.midnight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Patient ID: $idPatient',
                    style: TextStyle(
                      fontSize: 12,
                      color: MyoviaColors.texteSecondaire,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  // Badge "Dossier vérifié" retire : rien ne verifie le dossier
                  // (doc de design, partie 4).
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Card 2: Coordonnées de contact
            Carte(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: MyoviaColors.chairClair,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.badge_outlined, size: 16, color: MyoviaColors.chairProfonde),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Coordonnées de contact',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: MyoviaColors.midnight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  _ligneContact(
                    icone: Icons.mail_outline_rounded,
                    titre: 'Adresse e-mail',
                    valeur: email,
                  ),
                  const SizedBox(height: 12),
                  _ligneContact(
                    icone: Icons.phone_outlined,
                    titre: 'Numéro de téléphone',
                    valeur: telephone,
                    action: telBrut.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.copy_rounded, size: 16, color: MyoviaColors.texteSecondaire),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: telBrut));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Numéro copié')),
                              );
                            },
                          )
                        : null,
                  ),
                  const SizedBox(height: 12),
                  _ligneContact(
                    icone: Icons.cake_outlined,
                    titre: 'Date de naissance',
                    valeur: dateNaissance,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _ligneContact({
    required IconData icone,
    required String titre,
    required String valeur,
    Widget? action,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: MyoviaColors.creme.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: MyoviaColors.os),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: MyoviaColors.blanc,
              shape: BoxShape.circle,
            ),
            child: Icon(icone, size: 16, color: MyoviaColors.chairProfonde),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titre,
                  style: TextStyle(
                    fontSize: 11,
                    color: MyoviaColors.texteSecondaire,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  valeur,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: MyoviaColors.midnight,
                  ),
                ),
              ],
            ),
          ),
          if (action != null) action,
        ],
      ),
    );
  }
}
