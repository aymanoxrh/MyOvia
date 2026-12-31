import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../models/models.dart';
import 'env.dart';

// message model li kay-tbadel bin user w Myovia IA f diagnostic screen
class ChatMessage {
  final bool fromAI;
  final String text;
  final String inputType; // choices | slider | text
  final List<String>? choices;
  final int? questionIndex;
  final int? totalQuestions;

  const ChatMessage({
    required this.fromAI,
    required this.text,
    this.inputType = 'choices',
    this.choices,
    this.questionIndex,
    this.totalQuestions,
  });
}

// result li kayrj3 men Myovia IA: diagnostic + routine dyal jour 1
class ResultatIA {
  final Diagnostic diagnostic;
  final List<Exercice> routineJour1;

  const ResultatIA({required this.diagnostic, required this.routineJour1});
}

abstract class AiService {
  Future<ChatMessage> demarrerEntretien({
    required ZoneCorps zone,
    required Symptomes symptomes,
  });

  Future<ChatMessage?> repondre(String reponse);

  Future<ResultatIA> conclure();

  Future<List<Exercice>> genererRoutinePourSuivi(Suivi s);

  bool get consentementRequis => true;
}

// main engine dyal Myovia IA: kay-sowel user b base dyal muscle li khtar f 3D
// w kay-generi diagnostic + plan de traitement JSON mnin ysali l'entretien
class MyoviaAiService implements AiService {
  final String apiKey;
  final http.Client _client = http.Client();
  ZoneCorps? _zone;
  final List<String> _qaHistory = [];
  String _lastQuestion = '';
  int _cursor = 0;
  static const int _maxQuestions = 5;

  MyoviaAiService({required this.apiKey});

  @override
  bool get consentementRequis => true;

  @override
  Future<ChatMessage> demarrerEntretien({
    required ZoneCorps zone,
    required Symptomes symptomes,
  }) async {
    _zone = zone;
    _qaHistory.clear();
    _cursor = 1;

    final prompt = '''
Tu es Myovia IA, kinésithérapeute du sport et médecin traumatologue expert.
Le patient vient de cliquer directement sur le modèle anatomique 3D :
- Muscle / structure sélectionnée : "${zone.nomAffiche}" (ID anatomique : "${zone.idAnatomique}", côté : "${zone.cote.isEmpty ? 'non précisé' : zone.cote}").

MISSION CLINIQUE :
Mène un entretien progressif dynamique (5 questions au total, 1 question par étape) en t'adaptant STRICTEMENT à "${zone.nomAffiche}" et à sa biomécanique réelle.
NE JAMAIS mentionner les pieds, la marche ou les jambes si "${zone.nomAffiche}" est un muscle du haut du corps ou du tronc, sauf si une réponse du patient le justifie.

Pose maintenant ta PREMIÈRE question (courte, claire, bienveillante, en français) pour commencer à comprendre la douleur sur "${zone.nomAffiche}" (par exemple son ancienneté, les circonstances d'apparition ou les mouvements anatomiques précis qui déclenchent la douleur).

Choisis le widget interactif le mieux adapté dans "widgetType" :
- "choices" : 3 à 4 options claires et spécifiques à "${zone.nomAffiche}"
- "slider" : uniquement quand tu demandes l'intensité de la douleur de 1 à 10
- "text" : si une réponse libre courte est préférable

Réponds UNIQUEMENT avec un JSON valide :
{
  "question": "Ta première question ciblée sur ${zone.nomAffiche}",
  "widgetType": "choices",
  "choices": ["Choix 1", "Choix 2", "Choix 3"],
  "totalQuestions": $_maxQuestions
}
''';

    final res = await _callAi(prompt);
    if (res == null || (res['question']?.toString().trim().isEmpty ?? true)) {
      throw StateError('Myovia IA n\'a pas répondu. Vérifiez votre connexion.');
    }

    _lastQuestion = res['question'].toString().trim();
    final widgetType = _parseWidgetType(res['widgetType']);
    return ChatMessage(
      fromAI: true,
      text: _lastQuestion,
      inputType: widgetType,
      choices: widgetType == 'choices' && res['choices'] != null
          ? List<String>.from(res['choices'] as List)
          : null,
      questionIndex: 1,
      totalQuestions: (res['totalQuestions'] is int
              ? res['totalQuestions'] as int
              : _maxQuestions)
          .clamp(4, 6),
    );
  }

  @override
  Future<ChatMessage?> repondre(String reponse) async {
    // kan-zido jawab dyal user f history bach next question tkon smart
    _qaHistory.add('Q$_cursor ($_lastQuestion) -> Réponse patient: $reponse');
    _cursor++;
    if (_cursor > _maxQuestions) return null;

    final zone = _zone ??
        const ZoneCorps(idAnatomique: '', nomAffiche: 'Muscle ciblé', estMuscle: true);

    final prompt = '''
Tu es Myovia IA en cours d'entretien clinique pour le muscle / zone : "${zone.nomAffiche}" (ID : "${zone.idAnatomique}").

HISTORIQUE COMPLET DE L'ENTRETIEN JUSQU'ICI :
${_qaHistory.join('\n')}

MISSION CLINIQUE :
Analyse attentivement les réponses précédentes du patient et pose la question $_cursor sur $_maxQuestions (en français, concise, adaptée uniquement à "${zone.nomAffiche}" et à sa biomécanique).
Sujets importants à couvrir progressivement (sans répéter ce qui est déjà connu) :
- Depuis combien de temps la douleur est présente
- Intensité de la douleur (utilise "widgetType": "slider" si tu demandes l'intensité sur 10 et que ce n'est pas encore demandé)
- Localisation exacte et type de douleur (brûlure, aiguë, crampe, tension, décharge)
- Mouvements précis qui aggravent ou soulagent "${zone.nomAffiche}" / capacité fonctionnelle et gonflement

RÈGLE STRICTE :
- Zéro question hors-sujet (pas de question sur la marche/les pieds pour un muscle du bras, du dos ou de l'épaule).
- Si tu as déjà suffisamment d'informations (à partir de la question 4) pour poser un diagnostic et un protocole fiable, mets "done": true.

Réponds UNIQUEMENT avec un JSON valide :
{
  "done": false,
  "question": "Ta question suivante ciblée",
  "widgetType": "choices" ou "slider" ou "text",
  "choices": ["Choix 1", "Choix 2", "Choix 3"]
}
''';

    final res = await _callAi(prompt);
    if (res == null) {
      throw StateError('Impossible de joindre Myovia IA pour la question suivante.');
    }

    if (res['done'] == true) return null;
    final q = (res['question'] ?? '').toString().trim();
    if (q.isEmpty) return null;

    _lastQuestion = q;
    final widgetType = _parseWidgetType(res['widgetType']);
    return ChatMessage(
      fromAI: true,
      text: q,
      inputType: widgetType,
      choices: widgetType == 'choices' && res['choices'] != null
          ? List<String>.from(res['choices'] as List)
          : null,
      questionIndex: _cursor,
      totalQuestions: _maxQuestions,
    );
  }

  @override
  Future<ResultatIA> conclure() async {
    final z = _zone ??
        const ZoneCorps(idAnatomique: '', nomAffiche: 'Muscle ciblé', estMuscle: true);

    final prompt = '''
Tu es Myovia IA, médecin du sport et kinésithérapeute référent.
Voici le dossier complet du patient qui a sélectionné "${z.nomAffiche}" (ID : "${z.idAnatomique}") sur le modèle 3D et répondu à ton entretien clinique :

RÉPONSES DU PATIENT :
${_qaHistory.join('\n')}

MISSION :
1. Synthétise les symptômes déclarés dans "symptomes" (intensité estimée 1..10, typeDouleur, apparition, endroitExact, appuiOk, liste).
2. Établis une hypothèse clinique claire et adaptée strictement à "${z.nomAffiche}".
3. RÈGLES DE SÉCURITÉ MÉDICALE :
   - Si douleur >= 9/10, impotence motrice totale, suspicion de rupture/fracture/désinsertion ou hématome massif :
     "estRisque": true, "consultationRequise": true, "dureeEstimeeJours": 0, "routineJour1": []
   - Sinon :
     "estRisque": false, "consultationRequise": false, "dureeEstimeeJours": durée personnalisée entre 5 et 21 jours selon la sévérité réelle.
4. GÉNÈRE UN TRAITEMENT ET DES EXERCICES 100% PERSONNALISÉS POUR "${z.nomAffiche}" ET LES RÉPONSES DU PATIENT (aucun texte générique) :
   - "traitementConseille": 3 à 4 actions concrètes au format "Titre court : Consigne détaillée" adaptées uniquement à "${z.nomAffiche}".
   - "routineJour1": 3 à 4 exercices progressifs (nom, dureeMin, detail) adaptés exactement à la biomécanique de "${z.nomAffiche}" et au niveau de douleur du patient.

Réponds UNIQUEMENT avec un JSON valide :
{
  "hypothese": "Nom clinique précis de l'atteinte sur ${z.nomAffiche}",
  "stade": 1 ou 2 ou 3,
  "estRisque": false,
  "consultationRequise": false,
  "dureeEstimeeJours": 7,
  "symptomes": {
    "intensite": 6,
    "typeDouleur": "Tension",
    "apparition": "Cette semaine",
    "endroitExact": "${z.nomAffiche}",
    "appuiOk": true,
    "liste": ["Douleur localisée"]
  },
  "traitementConseille": [
    "Action 1 : Détail personnalisé pour ${z.nomAffiche}",
    "Action 2 : Détail personnalisé",
    "Action 3 : Détail personnalisé"
  ],
  "avertissements": [
    "Signal d'alerte clinique spécifique à surveiller"
  ],
  "routineJour1": [
    {
      "nom": "Exercice ciblé pour ${z.nomAffiche}",
      "dureeMin": 10,
      "detail": "Consigne biomécanique précise et sécurisée"
    }
  ]
}
''';

    final res = await _callAi(prompt);
    if (res == null) {
      throw StateError('Impossible de générer le diagnostic IA.');
    }

    final symMap = res['symptomes'] is Map
        ? (res['symptomes'] as Map).cast<String, dynamic>()
        : const <String, dynamic>{};

    final intensite = _parseInt(symMap['intensite'], fallback: 5).clamp(1, 10);
    final appuiOk = symMap['appuiOk'] is bool ? symMap['appuiOk'] as bool : true;

    final symptomes = Symptomes(
      symptomes: symMap['liste'] is List
          ? List<String>.from(symMap['liste'] as List)
          : const ['Douleur'],
      endroitExact: (symMap['endroitExact'] ?? z.nomAffiche).toString(),
      intensite: intensite,
      typeDouleur: (symMap['typeDouleur'] ?? '').toString(),
      apparition: (symMap['apparition'] ?? '').toString(),
      appuiOk: appuiOk,
    );

    // safety check: ila l-alam >= 9 wla ma kay9derch y-appuyi -> khas tbib machi auto-traitement
    final bool estRisque = (res['estRisque'] == true) ||
        (res['consultationRequise'] == true) ||
        !appuiOk ||
        intensite >= 9;

    final int duree = estRisque
        ? 0
        : _parseInt(res['dureeEstimeeJours'], fallback: 7).clamp(3, 30);

    final diagnostic = Diagnostic(
      id: 'diag-${DateTime.now().millisecondsSinceEpoch}',
      zoneId: z.idAnatomique,
      zoneNom: z.nomAffiche,
      symptomes: symptomes,
      hypothese: (res['hypothese'] ?? 'Évaluation sur ${z.nomAffiche}').toString(),
      stade: stadeFromInt(_parseInt(res['stade'], fallback: estRisque ? 3 : 1)),
      dureeEstimeeJours: duree,
      traitementConseille: List<String>.from(
          (res['traitementConseille'] ?? const []) as List),
      avertissements:
          List<String>.from((res['avertissements'] ?? const []) as List),
      consultationRequise: estRisque,
      creeLe: DateTime.now(),
    );

    final routine = estRisque
        ? const <Exercice>[]
        : ((res['routineJour1'] ?? const []) as List)
            .map((e) => Exercice.fromMap((e as Map).cast<String, dynamic>()))
            .toList();

    return ResultatIA(diagnostic: diagnostic, routineJour1: routine);
  }

  @override
  Future<List<Exercice>> genererRoutinePourSuivi(Suivi s) async {
    final prompt = '''
Tu es Myovia IA, kinésithérapeute du sport.
Génère la routine du Jour ${s.jourActuel} sur ${s.dureeJours} pour ce suivi :
- Muscle / zone : "${s.zoneNom}"
- Diagnostic : "${s.titre}"

Fournis 3 exercices sûrs, progressifs et 100% adaptés à "${s.zoneNom}" pour le jour ${s.jourActuel}.
Réponds UNIQUEMENT avec un JSON valide :
{
  "routine": [
    {"nom": "Nom de l'exercice", "dureeMin": 10, "detail": "Instruction précise"}
  ]
}
''';

    final res = await _callAi(prompt);
    if (res == null || res['routine'] is! List) return const [];
    return (res['routine'] as List)
        .map((e) => Exercice.fromMap((e as Map).cast<String, dynamic>()))
        .toList();
  }

  String _parseWidgetType(Object? raw) {
    final v = (raw ?? 'choices').toString().toLowerCase().trim();
    if (v == 'slider' || v == 'text' || v == 'choices') return v;
    return 'choices';
  }

  int _parseInt(Object? v, {required int fallback}) {
    if (v is int) return v;
    if (v is num) return v.round();
    return int.tryParse('$v') ?? fallback;
  }

  // hna kan-calliw engine dyal Myovia IA m3a fallback ila chi tier kan busy
  Future<Map<String, dynamic>?> _callAi(String prompt) async {
    const fallbackTiers = [
      'gemini-3.5-flash-lite',
      'gemini-flash-lite-latest',
      'gemini-3.5-flash',
      'gemini-flash-latest',
    ];

    for (var attempt = 0; attempt < 2; attempt++) {
      for (final tier in fallbackTiers) {
        final url = Uri.parse(
            'https://generativelanguage.googleapis.com/v1beta/models/$tier:generateContent?key=$apiKey');
        try {
          final response = await _client.post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': prompt}
                  ]
                }
              ],
              'generationConfig': {
                'temperature': 0.25,
                'responseMimeType': 'application/json',
              }
            }),
          ).timeout(const Duration(seconds: 8));

          if (response.statusCode >= 200 && response.statusCode < 300) {
            final decoded = jsonDecode(utf8.decode(response.bodyBytes));
            final candidates = decoded['candidates'] as List?;
            if (candidates != null && candidates.isNotEmpty) {
              final content = candidates[0]['content'];
              final parts = content['parts'] as List?;
              if (parts != null && parts.isNotEmpty) {
                final text = parts[0]['text'] as String?;
                if (text != null) {
                  // clean JSON ila l-model zad chi texte 9bel wla mor { }
                  var clean = text.trim();
                  final firstBrace = clean.indexOf('{');
                  final lastBrace = clean.lastIndexOf('}');
                  if (firstBrace != -1 &&
                      lastBrace != -1 &&
                      lastBrace > firstBrace) {
                    clean = clean.substring(firstBrace, lastBrace + 1);
                  }
                  final parsed = jsonDecode(clean);
                  if (parsed is Map) {
                    return parsed.cast<String, dynamic>();
                  }
                }
              }
            }
          } else {
            debugPrint(
                '[MyoviaAI] HTTP ${response.statusCode} (try ${attempt + 1})');
          }
        } catch (e) {
          debugPrint('[MyoviaAI] request error: $e');
        }
      }
      // small pause 9bel second try
      if (attempt == 0) {
        await Future<void>.delayed(const Duration(milliseconds: 600));
      }
    }
    return null;
  }
}

final aiServiceProvider = Provider<AiService>((ref) {
  return MyoviaAiService(apiKey: Env.aiApiKey);
});
