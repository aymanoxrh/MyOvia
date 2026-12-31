import 'package:flutter_test/flutter_test.dart';
import 'package:myovia/core/models/models.dart';

/// Tests de la partie "Modeles & Profil" (Personne 2).
void main() {
  group('Utilisateur', () {
    test('toMap -> fromMap garde toutes les informations', () {
      final u = Utilisateur(
        uid: 'abc123',
        nom: 'Youssef Alami',
        email: 'youssef@exemple.com',
        telephone: '0600000000',
        dateNaissance: DateTime(2002, 5, 14),
        consentementIA: false,
      );
      final copie = Utilisateur.fromMap(u.toMap(), uid: 'abc123');
      expect(copie.nom, u.nom);
      expect(copie.email, u.email);
      expect(copie.telephone, u.telephone);
      expect(copie.dateNaissance, u.dateNaissance);
      expect(copie.consentementIA, isFalse);
    });

    test('toMap ne contient jamais de mot de passe', () {
      final u = Utilisateur(uid: 'x', nom: 'A', email: 'a@b.c');
      expect(u.toMap().containsKey('motDePasse'), isFalse);
    });

    test('idPatient est stable et au bon format', () {
      final a = Utilisateur(uid: 'uid-42', nom: 'A', email: 'a@b.c');
      final b = Utilisateur(uid: 'uid-42', nom: 'B', email: 'b@b.c');
      expect(a.idPatient, b.idPatient);
      expect(a.idPatient, matches(RegExp(r'^#MY-\d{5}$')));
      expect(idPatientDepuisUid('uid-42'), a.idPatient);
    });

    test('prenom et initiales', () {
      final u = Utilisateur(uid: 'x', nom: '  Youssef   Alami ', email: '');
      expect(u.prenom, 'Youssef');
      expect(u.initiales, 'YA');
      expect(Utilisateur(uid: 'x', nom: '', email: '').initiales, 'MY');
    });
  });

  group('Lecture Firestore tolerante', () {
    test('les nombres stockes en double ne font pas planter fromMap', () {
      final s = Suivi.fromMap({
        'titre': 'Entorse',
        'dureeJours': 8.0,
        'jourActuel': 3.0,
        'creeLe': '2026-01-01T00:00:00.000',
      }, id: 's1');
      expect(s.dureeJours, 8);
      expect(s.jourActuel, 3);
    });

    test('Diagnostic aller-retour', () {
      final d = Diagnostic(
        id: 'd1',
        zoneId: 'Fibularis_longus_muscle',
        zoneNom: 'Fibularis longus muscle',
        symptomes: const Symptomes(intensite: 7, typeDouleur: 'Aiguë'),
        hypothese: 'Tendinopathie',
        stade: Stade.moderee,
        dureeEstimeeJours: 12,
        traitementConseille: const ['Glace', 'Repos actif'],
        creeLe: DateTime(2026, 3, 2),
      );
      final copie = Diagnostic.fromMap(d.toMap());
      expect(copie.stade, Stade.moderee);
      expect(copie.symptomes.intensite, 7);
      expect(copie.dureeEstimeeJours, 12);
      expect(copie.stade.labelComplet, 'Stade 2 · Modérée');
    });

    test('JourSuivi aller-retour', () {
      const j = JourSuivi(jour: 4, bilan: Bilan.bon, exercicesFaits: ['Glace']);
      final copie = JourSuivi.fromMap(j.toMap());
      expect(copie.jour, 4);
      expect(copie.bilan, Bilan.bon);
      expect(copie.exercicesFaits, ['Glace']);
    });
  });
}
