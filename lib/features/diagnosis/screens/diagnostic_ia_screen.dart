import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/constants/myovia_colors.dart';
import '../../../core/router/routes.dart';
import '../../../core/services/ai_service.dart';
import '../../../shared/widgets/common.dart';

// diagnostic IA: Myovia IA kay-sowel user b base dyal muscle li khtar f 3D
// w kay-bdel widgets (choices / slider / text) 3la hsab kola so2al
class DiagnosticIaScreen extends ConsumerStatefulWidget {
  const DiagnosticIaScreen({super.key});

  @override
  ConsumerState<DiagnosticIaScreen> createState() =>
      _DiagnosticIaScreenState();
}

class _DiagnosticIaScreenState extends ConsumerState<DiagnosticIaScreen> {
  final _reponse = TextEditingController();
  final _scroll = ScrollController();
  bool _demarre = false;
  double _sliderVal = 5;
  String? _erreur;
  String? _derniereReponse;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _peutDemarrer());
  }

  @override
  void dispose() {
    _reponse.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _peutDemarrer() async {
    final zone = ref.read(diagnosticProvider).zone;
    if (zone == null && mounted) {
      context.go(RouteNames.modele3d);
      return;
    }
    final consentement = ref.read(iaDisponibleProvider);
    if (!consentement && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(
            'Le diagnostic IA est désactivé. Activez-le dans Confidentialité et sécurité.'),
      ));
      context.push(RouteNames.confidentialite);
      return;
    }
    if (_demarre) return;
    _demarre = true;
    await _lancerPremierAppel();
  }

  Future<void> _lancerPremierAppel() async {
    setState(() => _erreur = null);
    try {
      await ref.read(diagnosticProvider.notifier).demarrerEntretien();
    } catch (_) {
      if (mounted) {
        setState(() => _erreur =
            'Myovia IA n\'a pas pu démarrer l\'analyse. Vérifiez votre connexion et réessayez.');
      }
    }
  }

  Future<void> _envoyer(String texte) async {
    final clean = texte.trim();
    if (clean.isEmpty) return;
    if (ref.read(diagnosticProvider).chargement) return;

    _reponse.clear();
    _derniereReponse = clean;
    setState(() {
      _erreur = null;
      _sliderVal = 5;
    });

    try {
      await ref.read(diagnosticProvider.notifier).repondre(clean);
    } catch (_) {
      if (mounted) {
        setState(() => _erreur =
            'Myovia IA n\'a pas répondu à temps. Appuyez sur Réessayer.');
      }
      return;
    }

    final etat = ref.read(diagnosticProvider);
    if (etat.entretienTermine && mounted) {
      await _finaliserDiagnostic();
    }
    _scrollBas();
  }

  Future<void> _finaliserDiagnostic() async {
    setState(() => _erreur = null);
    try {
      await ref.read(diagnosticProvider.notifier).conclure();
      if (mounted) context.pushReplacement(RouteNames.resultat);
    } catch (_) {
      if (mounted) {
        setState(() => _erreur =
            'Impossible de finaliser l’analyse Myovia IA. Réessayez.');
      }
    }
  }

  Future<void> _reessayer() async {
    final etat = ref.read(diagnosticProvider);
    if (etat.messages.isEmpty) {
      await _lancerPremierAppel();
    } else if (etat.entretienTermine) {
      await _finaliserDiagnostic();
    } else if (_derniereReponse != null) {
      setState(() => _erreur = null);
      try {
        await ref
            .read(diagnosticProvider.notifier)
            .repondre(_derniereReponse!, ajouterMessageUtilisateur: false);
        final maj = ref.read(diagnosticProvider);
        if (maj.entretienTermine && mounted) {
          await _finaliserDiagnostic();
        }
      } catch (_) {
        if (mounted) {
          setState(() => _erreur = 'Nouvel échec de connexion à Myovia IA.');
        }
      }
    }
  }

  void _scrollBas() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final etat = ref.watch(diagnosticProvider);
    final zone = etat.zone?.nomAffiche ?? 'Zone sélectionnée';

    final dernierIA = etat.messages
            .where((m) => m.fromAI)
            .fold<int?>(null, (acc, m) => m.questionIndex ?? acc) ??
        1;
    final total = etat.messages
            .where((m) => m.fromAI)
            .fold<int?>(null, (acc, m) => m.totalQuestions ?? acc) ??
        5;

    final ChatMessage? questionActive = (!etat.entretienTermine &&
            etat.messages.isNotEmpty &&
            etat.messages.last.fromAI)
        ? etat.messages.last
        : null;

    final precedentMessages = questionActive != null
        ? etat.messages.sublist(0, etat.messages.length - 1)
        : etat.messages;

    return Scaffold(
      backgroundColor: MyoviaColors.creme,
      body: SafeArea(
        child: Column(
          children: [
            // header dyal screen
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: MyoviaSpace.page, vertical: 10),
              child: Row(
                children: [
                  const BoutonRetour(),
                  const SizedBox(width: 12),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: MyoviaColors.chairClair,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: MyoviaColors.chair.withValues(alpha: 0.35)),
                    ),
                    child: const Icon(Icons.auto_awesome_rounded,
                        color: MyoviaColors.chair, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Diagnostic Myovia IA',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: MyoviaColors.midnight,
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: MyoviaColors.chair,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                zone,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: MyoviaColors.chairProfonde,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // progress bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Entretien clinique adaptatif',
                        style: TextStyle(
                          fontSize: 12,
                          color: MyoviaColors.texteSecondaire,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        'Question $dernierIA sur $total',
                        style: const TextStyle(
                          fontSize: 12,
                          color: MyoviaColors.chair,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: total == 0 ? 0 : (dernierIA / total).clamp(0.0, 1.0),
                      minHeight: 5,
                      backgroundColor: MyoviaColors.os,
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(MyoviaColors.chair),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // body dyal questions progressives
            Expanded(
              child: etat.messages.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: _erreur != null
                            ? _carteErreur(_erreur!)
                            : Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const CircularProgressIndicator(
                                      color: MyoviaColors.chair),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Myovia IA analyse "$zone" et prépare votre première question...',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: MyoviaColors.midnight,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    )
                  : ListView(
                      controller: _scroll,
                      padding: const EdgeInsets.symmetric(
                          horizontal: MyoviaSpace.page, vertical: 6),
                      children: [
                        // les reponses li fatou
                        ...precedentMessages.map((m) => m.fromAI
                            ? _resumeQuestionPrecedente(m.text)
                            : _bulleUser(m.text)),

                        // question active b widget dyalha
                        if (questionActive != null && !etat.chargement)
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            child: _carteQuestionWidget(
                              key: ValueKey(
                                  'q-${questionActive.questionIndex}-${questionActive.text}'),
                              question: questionActive,
                            ),
                          ),

                        if (etat.chargement)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 22),
                            child: Carte(
                              padding: const EdgeInsets.all(20),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: MyoviaColors.chair,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      etat.entretienTermine
                                          ? 'Myovia IA génère votre diagnostic et votre protocole personnalisé pour $zone...'
                                          : 'Myovia IA prépare la question suivante...',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: MyoviaColors.midnight,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                        if (_erreur != null) ...[
                          const SizedBox(height: 10),
                          _carteErreur(_erreur!),
                        ],
                      ],
                    ),
            ),

            // input libre ila user bgha y-kteb jawab b yddo
            if (questionActive != null &&
                !etat.chargement &&
                questionActive.inputType != 'slider')
              Container(
                padding: const EdgeInsets.only(
                  left: MyoviaSpace.page,
                  right: MyoviaSpace.page,
                  top: 8,
                  bottom: 14,
                ),
                decoration: BoxDecoration(
                  color: MyoviaColors.creme,
                  boxShadow: [
                    BoxShadow(
                      color: MyoviaColors.midnight.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: MyoviaColors.blanc,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: MyoviaColors.os),
                        ),
                        child: TextField(
                          controller: _reponse,
                          textInputAction: TextInputAction.send,
                          onSubmitted: _envoyer,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: MyoviaColors.midnight,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Ou précisez votre réponse librement...',
                            hintStyle: TextStyle(
                              fontSize: 13,
                              color: MyoviaColors.texteSecondaire
                                  .withValues(alpha: 0.7),
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: MyoviaColors.chair,
                      shape: const CircleBorder(),
                      elevation: 2,
                      shadowColor: MyoviaColors.chair.withValues(alpha: 0.35),
                      child: InkWell(
                        onTap: () => _envoyer(_reponse.text),
                        customBorder: const CircleBorder(),
                        child: const SizedBox(
                          width: 46,
                          height: 46,
                          child: Icon(
                            Icons.send_rounded,
                            color: MyoviaColors.blanc,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _carteQuestionWidget({
    required Key key,
    required ChatMessage question,
  }) {
    final isSlider = question.inputType == 'slider';
    final choices = question.choices ?? const <String>[];

    String sliderBadge = 'Douleur modérée';
    if (_sliderVal >= 7) {
      sliderBadge = 'Douleur forte';
    } else if (_sliderVal <= 3) {
      sliderBadge = 'Douleur légère';
    }

    return Carte(
      key: key,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: MyoviaColors.chairClair,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.auto_awesome,
                        size: 12, color: MyoviaColors.chairProfonde),
                    const SizedBox(width: 5),
                    Text(
                      'Question ${question.questionIndex ?? 1}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: MyoviaColors.chairProfonde,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            question.text,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.35,
              color: MyoviaColors.midnight,
            ),
          ),
          const SizedBox(height: 18),

          if (isSlider) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '${_sliderVal.round()}',
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: MyoviaColors.midnight,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      '/ 10',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: MyoviaColors.texteSecondaire,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: MyoviaColors.chairClair,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    sliderBadge,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: MyoviaColors.chairProfonde,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: MyoviaColors.chair,
                inactiveTrackColor: MyoviaColors.os,
                thumbColor: MyoviaColors.chair,
                overlayColor: MyoviaColors.chair.withValues(alpha: 0.16),
                trackHeight: 7,
                thumbShape:
                    const RoundSliderThumbShape(enabledThumbRadius: 11),
              ),
              child: Slider(
                value: _sliderVal,
                min: 1,
                max: 10,
                divisions: 9,
                onChanged: (v) => setState(() => _sliderVal = v),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Faible (1)',
                      style: TextStyle(
                          fontSize: 11, color: MyoviaColors.texteSecondaire)),
                  Text('Modérée (5)',
                      style: TextStyle(
                          fontSize: 11, color: MyoviaColors.texteSecondaire)),
                  Text('Intense (10)',
                      style: TextStyle(
                          fontSize: 11, color: MyoviaColors.texteSecondaire)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: BoutonPrincipal(
                'Valider (${_sliderVal.round()}/10)',
                onPressed: () =>
                    _envoyer('Intensité : ${_sliderVal.round()}/10'),
              ),
            ),
          ] else if (choices.isNotEmpty) ...[
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: choices
                  .map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        onTap: () => _envoyer(c),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: MyoviaColors.creme,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color:
                                    MyoviaColors.chair.withValues(alpha: 0.45),
                                width: 1.2),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  c,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: MyoviaColors.midnight,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward_ios_rounded,
                                  size: 14, color: MyoviaColors.chair),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ] else ...[
            const Text(
              'Saisissez votre réponse dans le champ ci-dessous puis validez.',
              style: TextStyle(
                fontSize: 12.5,
                color: MyoviaColors.texteSecondaire,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _resumeQuestionPrecedente(String texte) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, right: 32),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: MyoviaColors.blanc.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: MyoviaColors.os),
        ),
        child: Text(
          texte,
          style: const TextStyle(
            fontSize: 12.5,
            color: MyoviaColors.texteSecondaire,
            height: 1.3,
          ),
        ),
      ),
    );
  }

  Widget _bulleUser(String texte) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, left: 48),
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          decoration: BoxDecoration(
            color: MyoviaColors.chair,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: MyoviaColors.chair.withValues(alpha: 0.22),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            texte,
            style: const TextStyle(
              fontSize: 13,
              color: MyoviaColors.blanc,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _carteErreur(String msg) {
    return Carte(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: MyoviaColors.erreur, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  msg,
                  style: const TextStyle(
                    fontSize: 13,
                    color: MyoviaColors.erreur,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: BoutonSecondaire(
              'Réessayer',
              icone: Icons.refresh_rounded,
              onPressed: _reessayer,
            ),
          ),
        ],
      ),
    );
  }
}
