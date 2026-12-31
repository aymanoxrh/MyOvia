import 'package:flutter/material.dart';

import '../../../core/constants/myovia_colors.dart';
import '../../../shared/widgets/common.dart';

/// Politique de confidentialité — Texte honnête et conforme aux directives de la spec (design doc §2.4 / §4).
class PolitiqueScreen extends StatelessWidget {
  const PolitiqueScreen({super.key});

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
              'Politique de confidentialité',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: MyoviaColors.midnight,
              ),
            ),
            const SizedBox(height: 20),

            Carte(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionNumerotee(
                    numero: '1',
                    titre: 'Les données que nous utilisons',
                    texte: 'Suivi biomécanique, réponses aux bilans d\'auto-évaluation et données de profil strictement nécessaires au calibrage de vos exercices et au suivi de rééducation.',
                  ),
                  const SizedBox(height: 18),
                  _sectionNumerotee(
                    numero: '2',
                    titre: 'Où elles sont conservées',
                    texte: 'Vos données sont enregistrées dans votre espace personnel sur Google Firebase (Cloud Firestore), accessible uniquement avec votre compte. Une copie est gardée sur votre téléphone pour fonctionner sans connexion.',
                  ),
                  const SizedBox(height: 18),
                  _sectionNumerotee(
                    numero: '3',
                    titre: 'L\'intelligence artificielle',
                    texte: 'Si vous l\'autorisez dans Confidentialité et sécurité, la zone choisie et vos réponses sont envoyées au service Google Gemini pour générer les questions, l\'hypothèse et les exercices. Aucune donnée n\'est utilisée à des fins publicitaires.',
                  ),
                  const SizedBox(height: 18),
                  _sectionNumerotee(
                    numero: '4',
                    titre: 'Vos droits',
                    texte: 'Conformément à la loi 09-08 sur la protection des données personnelles, vous pouvez consulter et modifier vos informations dans votre profil, et supprimer votre compte avec toutes vos données depuis Confidentialité et sécurité.',
                  ),
                  const SizedBox(height: 18),
                  _sectionNumerotee(
                    numero: '5',
                    titre: 'Nous contacter',
                    texte: 'Myovia est un projet étudiant de la Faculté des Sciences d\'Oujda. Pour toute question sur vos données, contactez l\'équipe du projet. Les comptes utilisés pendant les tests sont fictifs.',
                  ),
                  const SizedBox(height: 24),
                  Divider(color: MyoviaColors.os.withValues(alpha: 0.8), height: 1),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      'Myovia ne remplace pas un avis médical.',
                      style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: MyoviaColors.texteSecondaire,
                      ),
                    ),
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

  Widget _sectionNumerotee({
    required String numero,
    required String titre,
    required String texte,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '$numero. ',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: MyoviaColors.chairProfonde,
              ),
            ),
            Expanded(
              child: Text(
                titre,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: MyoviaColors.midnight,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          texte,
          style: TextStyle(
            fontSize: 13,
            color: MyoviaColors.midnight.withValues(alpha: 0.85),
            height: 1.45,
          ),
        ),
      ],
    );
  }
}
