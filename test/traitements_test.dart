import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myovia/app/providers.dart';
import 'package:myovia/core/models/models.dart';
import 'package:myovia/features/treatments/screens/traitements_screen.dart';

/// Tests de l'ecran Traitements (Personne 4).
void main() {
  // En test, Flutter remplace les polices par une police "carree" plus large :
  // la barre du bas deborderait sur une largeur de telephone. On utilise donc
  // un ecran plus large (le rendu reel sur telephone est verifie a part).
  void tailleTelephone(WidgetTester tester) {
    tester.view.physicalSize = const Size(700, 1500);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  Widget ecran(List<Suivi> suivis) => ProviderScope(
        overrides: [suivisProvider.overrideWith((ref) async => suivis)],
        child: const MaterialApp(home: TraitementsScreen()),
      );

  Suivi suivi(String id, String zone, {bool resolu = false}) => Suivi(
        id: id,
        diagnosticId: 'd-$id',
        zoneNom: zone,
        titre: 'Entorse',
        dureeJours: 8,
        jourActuel: 3,
        resolu: resolu,
        creeLe: DateTime(2026, 12, 1),
      );

  testWidgets('sans suivi : message « Aucun traitement actif »', (tester) async {
    tailleTelephone(tester);
    await tester.pumpWidget(ecran(const []));
    await tester.pumpAndSettle();
    expect(find.text('Aucun traitement actif'), findsOneWidget);
  });

  testWidgets('un suivi résolu n\'apparaît pas dans les actifs', (tester) async {
    tailleTelephone(tester);
    await tester.pumpWidget(ecran([suivi('s1', 'Cheville droite', resolu: true)]));
    await tester.pumpAndSettle();
    expect(find.text('Aucun traitement actif'), findsOneWidget);
    expect(find.text('Cheville droite'), findsNothing);
  });

  testWidgets('un suivi en cours est affiché', (tester) async {
    tailleTelephone(tester);
    await tester.pumpWidget(ecran([suivi('s2', 'Genou gauche')]));
    await tester.pumpAndSettle();
    expect(find.text('Genou gauche'), findsOneWidget);
    expect(find.text('Aucun traitement actif'), findsNothing);
  });
}
