import 'package:flutter_test/flutter_test.dart';
import 'package:myovia/core/models/models.dart';

void main() {
  group('dynamic recovery duration', () {
    test('Suivi keeps AI-provided plan length', () {
      final suivi = Suivi(
        id: 's1',
        diagnosticId: 'd1',
        zoneNom: 'Cheville droite',
        titre: 'Entorse',
        dureeJours: 8,
        jourActuel: 3,
        creeLe: DateTime(2026, 1, 1),
      );
      expect(suivi.dureeJours, 8);
      expect(suivi.estTermine, isFalse);
      expect(Suivi.fromMap(suivi.toMap(), id: 's1').dureeJours, 8);
    });

    test('Zone labels replace anatomical underscores', () {
      final zone = ZoneCorps.fromMeshId('Fibularis_longus_muscle_right');
      expect(zone.nomAffiche, 'Fibularis longus muscle right');
      expect(zone.estMuscle, isTrue);
      expect(zone.cote, 'droit');
    });
  });
}
