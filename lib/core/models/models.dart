/// Domain models for Myovia.
///
/// Length of a recovery plan is NOT fixed at 15 days: it comes from the AI
/// diagnosis (`dureeEstimeeJours`) per the master spec §6 (e.g. 10–15 days,
/// or 5, 8, 21… depending on injury severity). The UI renders "Jour X sur N".
library;

/// Severity grade returned by the AI (Stade 1–3 per master spec §6).
enum Stade {
  legere('Légère'),
  moderee('Modérée'),
  severe('Sévère');

  final String label;
  const Stade(this.label);
}

Stade stadeFromInt(int v) =>
    v <= 1 ? Stade.legere : (v == 2 ? Stade.moderee : Stade.severe);

int stadeToInt(Stade s) => switch (s) {
      Stade.legere => 1,
      Stade.moderee => 2,
      Stade.severe => 3,
    };

/// Libelle complet ("Stade 1 · Légère"). L'ancienne extension s'appelait
/// aussi `label` et etait donc masquee par le champ de l'enum.
extension StadeLabelComplet on Stade {
  String get labelComplet => 'Stade ${stadeToInt(this)} · $label';
}

/// Daily check-in feedback (design doc: Mauvais / Moyen / Bon).
enum Bilan { mauvais, moyen, bon }

Bilan bilanFromName(String? n) => switch (n) {
      'mauvais' => Bilan.mauvais,
      'moyen' => Bilan.moyen,
      _ => Bilan.bon,
    };

extension BilanLabel on Bilan {
  String get label => switch (this) {
        Bilan.mauvais => 'Mauvais',
        Bilan.moyen => 'Moyen',
        Bilan.bon => 'Bon',
      };
}

/// A body zone selected on the 3D model.
/// Raw mesh id kept verbatim (e.g. `Fibularis_longus_muscle`);
/// display name derived per spec fix #7 (underscores → spaces, capitalize).
class ZoneCorps {
  final String idAnatomique;
  final String nomAffiche;
  final bool estMuscle; // false => bone
  final String cote; // 'gauche' | 'droit' | ''

  const ZoneCorps({
    required this.idAnatomique,
    required this.nomAffiche,
    required this.estMuscle,
    this.cote = '',
  });

  factory ZoneCorps.fromMeshId(String meshId) {
    final parts = meshId.split('_').where((p) => p.isNotEmpty).toList();
    var estMuscle = meshId.toLowerCase().contains('muscle') ||
        meshId.toLowerCase().contains('tendon');
    var cote = '';
    if (parts.any((p) => p.toLowerCase() == 'left')) cote = 'gauche';
    if (parts.any((p) => p.toLowerCase() == 'right')) cote = 'droit';

    // Spec fix #7: underscores → spaces, first letter capitalized.
    var nom = meshId.replaceAll('_', ' ').trim();
    if (nom.isNotEmpty) {
      nom = nom[0].toUpperCase() + nom.substring(1);
    }
    return ZoneCorps(
      idAnatomique: meshId,
      nomAffiche: nom,
      estMuscle: estMuscle,
      cote: cote,
    );
  }

  Map<String, dynamic> toMap() => {
        'idAnatomique': idAnatomique,
        'nomAffiche': nomAffiche,
        'estMuscle': estMuscle,
        'cote': cote,
      };

  factory ZoneCorps.fromMap(Map<String, dynamic> m) => ZoneCorps(
        idAnatomique: (m['idAnatomique'] ?? '') as String,
        nomAffiche: (m['nomAffiche'] ?? '') as String,
        estMuscle: (m['estMuscle'] ?? true) as bool,
        cote: (m['cote'] ?? '') as String,
      );
}

/// Step 1 of the diagnostic flow — "Vos symptômes" screen data.
class Symptomes {
  final List<String> symptomes; // Douleur, Gonflement, Blocage, Instabilité…
  final String endroitExact;
  final int intensite; // 1–10
  final String typeDouleur; // Aiguë, Sourde, Brûlure, Picotements…
  final String apparition; // 'Pendant le sport' | 'Après' | 'Progressive' | 'Traumatisme'
  final bool appuiOk; // can bear weight

  const Symptomes({
    this.symptomes = const [],
    this.endroitExact = '',
    this.intensite = 5,
    this.typeDouleur = '',
    this.apparition = '',
    this.appuiOk = true,
  });

  Map<String, dynamic> toMap() => {
        'symptomes': symptomes,
        'endroitExact': endroitExact,
        'intensite': intensite,
        'typeDouleur': typeDouleur,
        'apparition': apparition,
        'appuiOk': appuiOk,
      };

  factory Symptomes.fromMap(Map<String, dynamic> m) => Symptomes(
        symptomes: List<String>.from((m['symptomes'] ?? const []) as List),
        endroitExact: (m['endroitExact'] ?? '') as String,
        intensite: ((m['intensite'] ?? 5) as num).toInt(),
        typeDouleur: (m['typeDouleur'] ?? '') as String,
        apparition: (m['apparition'] ?? '') as String,
        appuiOk: (m['appuiOk'] ?? true) as bool,
      );
}

/// One exercise of a daily routine.
class Exercice {
  final String nom;
  final int dureeMin;
  final String detail;

  const Exercice({required this.nom, required this.dureeMin, this.detail = ''});

  Map<String, dynamic> toMap() =>
      {'nom': nom, 'dureeMin': dureeMin, 'detail': detail};

  factory Exercice.fromMap(Map<String, dynamic> m) => Exercice(
        nom: (m['nom'] ?? '') as String,
        dureeMin: ((m['dureeMin'] ?? 10) as num).toInt(),
        detail: (m['detail'] ?? '') as String,
      );
}

/// The AI's diagnostic hypothesis (master spec §6 structured JSON).
class Diagnostic {
  final String id;
  final String zoneId; // anatomical id
  final String zoneNom;
  final Symptomes symptomes;
  final String hypothese; // e.g. "Entorse légère du genou"
  final Stade stade;
  final int dureeEstimeeJours; // ← plan length decided by AI, not fixed
  final List<String> traitementConseille; // Glace, Repos actif, Contention…
  final List<String> avertissements; // clinical safety guardrails
  final bool consultationRequise; // red flags => see a doctor
  final DateTime creeLe;

  const Diagnostic({
    required this.id,
    required this.zoneId,
    required this.zoneNom,
    required this.symptomes,
    required this.hypothese,
    required this.stade,
    required this.dureeEstimeeJours,
    required this.traitementConseille,
    this.avertissements = const [],
    this.consultationRequise = false,
    required this.creeLe,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'zoneId': zoneId,
        'zoneNom': zoneNom,
        'symptomes': symptomes.toMap(),
        'hypothese': hypothese,
        'stade': stadeToInt(stade),
        'dureeEstimeeJours': dureeEstimeeJours,
        'traitementConseille': traitementConseille,
        'avertissements': avertissements,
        'consultationRequise': consultationRequise,
        'creeLe': creeLe.toIso8601String(),
      };

  factory Diagnostic.fromMap(Map<String, dynamic> m, {String? id}) => Diagnostic(
        id: (id != null && id.isNotEmpty) ? id : (m['id'] ?? '') as String,
        zoneId: (m['zoneId'] ?? '') as String,
        zoneNom: (m['zoneNom'] ?? '') as String,
        symptomes: Symptomes.fromMap(
            ((m['symptomes'] ?? const <String, dynamic>{}) as Map)
                .cast<String, dynamic>()),
        hypothese: (m['hypothese'] ?? '') as String,
        stade: stadeFromInt(((m['stade'] ?? 1) as num).toInt()),
        dureeEstimeeJours: ((m['dureeEstimeeJours'] ?? 10) as num).toInt(),
        traitementConseille:
            List<String>.from((m['traitementConseille'] ?? const []) as List),
        avertissements:
            List<String>.from((m['avertissements'] ?? const []) as List),
        consultationRequise: (m['consultationRequise'] ?? false) as bool,
        creeLe: DateTime.tryParse((m['creeLe'] ?? '') as String) ??
            DateTime.now(),
      );
}

/// A recovery follow-up ("suivi") built from a diagnosis. Duration is the
/// AI-estimated number of days — the UI shows "Jour X sur N".
class Suivi {
  final String id;
  final String diagnosticId;
  final String zoneNom;
  final String titre; // e.g. "Entorse légère du genou"
  final int dureeJours; // from AI estimate
  final int jourActuel; // 1-based
  final bool resolu;
  final DateTime creeLe;
  final List<Exercice> routine;
  final List<String> conseils;
  /// Jour pour lequel [routine] a ete generee : si le suivi avance,
  /// une nouvelle routine est demandee a l'IA.
  final int routinePourJour;

  const Suivi({
    required this.id,
    required this.diagnosticId,
    required this.zoneNom,
    required this.titre,
    required this.dureeJours,
    this.jourActuel = 1,
    this.resolu = false,
    required this.creeLe,
    this.routine = const [],
    this.conseils = const [],
    this.routinePourJour = 1,
  });

  bool get estTermine => jourActuel >= dureeJours;

  Suivi copyWith({
    String? id,
    String? diagnosticId,
    String? zoneNom,
    String? titre,
    int? dureeJours,
    int? jourActuel,
    bool? resolu,
    DateTime? creeLe,
    List<Exercice>? routine,
    List<String>? conseils,
    int? routinePourJour,
  }) =>
      Suivi(
        id: id ?? this.id,
        diagnosticId: diagnosticId ?? this.diagnosticId,
        zoneNom: zoneNom ?? this.zoneNom,
        titre: titre ?? this.titre,
        dureeJours: dureeJours ?? this.dureeJours,
        jourActuel: jourActuel ?? this.jourActuel,
        resolu: resolu ?? this.resolu,
        creeLe: creeLe ?? this.creeLe,
        routine: routine ?? this.routine,
        conseils: conseils ?? this.conseils,
        routinePourJour: routinePourJour ?? this.routinePourJour,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'diagnosticId': diagnosticId,
        'zoneNom': zoneNom,
        'titre': titre,
        'dureeJours': dureeJours,
        'jourActuel': jourActuel,
        'resolu': resolu,
        'creeLe': creeLe.toIso8601String(),
        'routine': routine.map((e) => e.toMap()).toList(),
        'conseils': conseils,
        'routinePourJour': routinePourJour,
      };

  factory Suivi.fromMap(Map<String, dynamic> m, {String? id}) => Suivi(
        id: (id != null && id.isNotEmpty) ? id : (m['id'] ?? '') as String,
        diagnosticId: (m['diagnosticId'] ?? '') as String,
        zoneNom: (m['zoneNom'] ?? '') as String,
        titre: (m['titre'] ?? '') as String,
        dureeJours: ((m['dureeJours'] ?? 10) as num).toInt(),
        jourActuel: ((m['jourActuel'] ?? 1) as num).toInt(),
        resolu: (m['resolu'] ?? false) as bool,
        creeLe: DateTime.tryParse((m['creeLe'] ?? '') as String) ??
            DateTime.now(),
        routine: ((m['routine'] ?? const []) as List)
            .map((e) => Exercice.fromMap((e as Map).cast<String, dynamic>()))
            .toList(),
        conseils: List<String>.from((m['conseils'] ?? const []) as List),
        routinePourJour: ((m['routinePourJour'] ?? 1) as num).toInt(),
      );
}

/// One day's record inside a follow-up.
class JourSuivi {
  final int jour;
  final Bilan bilan;
  final List<String> exercicesFaits;
  final DateTime? enregistreLe;

  const JourSuivi({
    required this.jour,
    this.bilan = Bilan.moyen,
    this.exercicesFaits = const [],
    this.enregistreLe,
  });

  Map<String, dynamic> toMap() => {
        'jour': jour,
        'bilan': bilan.name,
        'exercicesFaits': exercicesFaits,
        'enregistreLe': enregistreLe?.toIso8601String(),
      };

  factory JourSuivi.fromMap(Map<String, dynamic> m) => JourSuivi(
        jour: ((m['jour'] ?? 1) as num).toInt(),
        bilan: bilanFromName(m['bilan'] as String?),
        exercicesFaits:
            List<String>.from((m['exercicesFaits'] ?? const []) as List),
        enregistreLe: DateTime.tryParse((m['enregistreLe'] ?? '') as String),
      );
}

/// Clinical article ("Actualités").
class Article {
  final String id;
  final String titre;
  final String categorie; // Tous, Genou, Épaule, Cheville, Dos
  final String resume;
  final String contenu;
  final String pointsCles; // "À retenir"
  final String source; // real citation (spec fix #2)
  final int minutesLecture;
  final String illustration; // asset path or ''

  const Article({
    required this.id,
    required this.titre,
    required this.categorie,
    required this.resume,
    required this.contenu,
    required this.pointsCles,
    required this.source,
    this.minutesLecture = 4,
    this.illustration = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'titre': titre,
        'categorie': categorie,
        'resume': resume,
        'contenu': contenu,
        'pointsCles': pointsCles,
        'source': source,
        'minutesLecture': minutesLecture,
        'illustration': illustration,
      };

  factory Article.fromMap(Map<String, dynamic> m) => Article(
        id: (m['id'] ?? '') as String,
        titre: (m['titre'] ?? '') as String,
        categorie: (m['categorie'] ?? '') as String,
        resume: (m['resume'] ?? '') as String,
        contenu: (m['contenu'] ?? '') as String,
        pointsCles: (m['pointsCles'] ?? '') as String,
        source: (m['source'] ?? '') as String,
        minutesLecture: ((m['minutesLecture'] ?? 4) as num).toInt(),
        illustration: (m['illustration'] ?? '') as String,
      );
}

/// Identifiant patient stable (#MY-12345) calcule a partir de l'uid.
/// `String.hashCode` n'est pas stable en Dart (il change entre le web,
/// Android et les versions), donc on utilise un calcul simple et fixe.
/// Les valeurs restent < 2^31 : meme resultat sur le web et sur mobile.
String idPatientDepuisUid(String uid) {
  var h = 7;
  for (final c in uid.codeUnits) {
    h = (h * 31 + c) % 1000003;
  }
  return '#MY-${(h % 100000).toString().padLeft(5, '0')}';
}

/// Myovia user profile.
class Utilisateur {
  final String uid;
  final String nom;
  final String email;
  final String telephone;
  final DateTime? dateNaissance;
  final String idPatient; // #MY-84920 style, derived from uid
  final bool consentementIA;

  Utilisateur({
    required this.uid,
    required this.nom,
    required this.email,
    this.telephone = '',
    this.dateNaissance,
    this.consentementIA = true,
  }) : idPatient = idPatientDepuisUid(uid);

  Map<String, dynamic> toMap() => {
        'nom': nom,
        'email': email,
        'telephone': telephone,
        'dateNaissance': dateNaissance?.toIso8601String(),
        'consentementIA': consentementIA,
      };

  factory Utilisateur.fromMap(Map<String, dynamic> m,
      {required String uid}) =>
      Utilisateur(
        uid: uid,
        nom: (m['nom'] ?? '') as String,
        email: (m['email'] ?? '') as String,
        telephone: (m['telephone'] ?? '') as String,
        dateNaissance:
            DateTime.tryParse((m['dateNaissance'] ?? '') as String),
        consentementIA: (m['consentementIA'] ?? true) as bool,
      );

  /// "Bonjour, Alex" — first name only.
  String get prenom {
    final trimmed = nom.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  /// User initials computed from full name (e.g. "Youssef Alami" -> "YA").
  String get initiales {
    final parts = nom.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'MY';
    if (parts.length == 1) {
      final w = parts.first;
      return w.substring(0, w.length >= 2 ? 2 : 1).toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}
