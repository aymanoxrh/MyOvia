import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../core/constants/myovia_colors.dart';
import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../shared/widgets/bottom_bar.dart';
import '../../../shared/widgets/common.dart';

/// Accueil — salutation avec avatar AL, barre de recherche, bannière « Vous êtes blessé ? »,
/// cartes de suivis en cours côte à côte, historique des blessures, barre flottante (design doc §2.2).
class AccueilScreen extends ConsumerStatefulWidget {
  const AccueilScreen({super.key});

  @override
  ConsumerState<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends ConsumerState<AccueilScreen> {
  final TextEditingController _rechercheCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Une fois l'Accueil affiche, on (re)programme les rappels de l'utilisateur.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(notificationsSettingsProvider.notifier).synchroniserRappels();
    });
  }

  @override
  void dispose() {
    _rechercheCtrl.dispose();
    super.dispose();
  }

  void _rechercherDansActualites([String? value]) {
    final q = (value ?? _rechercheCtrl.text).trim();
    ref.read(actualitesRechercheProvider.notifier).state = q;
    FocusScope.of(context).unfocus();
    if (q.isEmpty) {
      context.go(RouteNames.actualites);
    } else {
      context.go('${RouteNames.actualites}?q=${Uri.encodeComponent(q)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final utilisateur = ref.watch(utilisateurProvider).value;
    final suivis = ref.watch(suivisProvider);
    final listeSuivis = suivis.value ?? const <Suivi>[];
    final actifs = listeSuivis.where((s) => !s.resolu).toList();
    final diagnostics = ref.watch(diagnosticsProvider).value ?? const <Diagnostic>[];

    // Format current date in French e.g. "Jeudi 24 Octobre"
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE d MMMM', 'fr_FR').format(now);
    final dateAffichee = dateStr.isNotEmpty
        ? dateStr[0].toUpperCase() + dateStr.substring(1)
        : 'Aujourd\'hui';

    final prenom = (utilisateur?.prenom.isNotEmpty == true)
        ? utilisateur!.prenom
        : (utilisateur?.nom.isNotEmpty == true ? utilisateur!.nom : 'Patient');
    final initiales = utilisateur?.initiales ?? 'MY';

    return Scaffold(
      backgroundColor: MyoviaColors.creme,
      body: SafeArea(
        child: Stack(
          children: [
            RefreshIndicator(
              color: MyoviaColors.chair,
              onRefresh: () async {
                ref.invalidate(suivisProvider);
                ref.invalidate(diagnosticsProvider);
              },
              child: ListView(
                padding: const EdgeInsets.only(
                  left: MyoviaSpace.page,
                  right: MyoviaSpace.page,
                  top: 12,
                  bottom: 110,
                ),
                children: [
                  // ── Top Bar: Avatar initials, Bonjour Alex, Date, Bell ────
                  Row(
                    children: [
                      // Avatar circle (taps -> Profil)
                      InkWell(
                        onTap: () => context.push(RouteNames.profil),
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: MyoviaColors.chair.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: MyoviaColors.chair.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            initiales,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: MyoviaColors.chairProfonde,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Greetings & Date
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Bonjour, $prenom',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: MyoviaColors.midnight,
                              ),
                            ),
                            Text(
                              dateAffichee,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: MyoviaColors.texteSecondaire,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Notifications bell
                      _boutonRond(
                        icone: Icons.notifications_none_rounded,
                        onTap: () => context.push(RouteNames.notifications),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ── Search Bar: « Rechercher une blessure... » ────────────
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    decoration: BoxDecoration(
                      color: MyoviaColors.blanc,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: MyoviaColors.os, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: MyoviaColors.midnight.withValues(alpha: 0.02),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.search_rounded,
                          color: MyoviaColors.midnight.withValues(alpha: 0.45),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _rechercheCtrl,
                            textInputAction: TextInputAction.search,
                            onSubmitted: _rechercherDansActualites,
                            style: const TextStyle(
                              fontSize: 13,
                              color: MyoviaColors.midnight,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Rechercher une blessure, un article...',
                              hintStyle: TextStyle(
                                fontSize: 13,
                                color: MyoviaColors.texteSecondaire.withValues(alpha: 0.65),
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => _rechercherDansActualites(),
                          tooltip: 'Rechercher dans Actualités',
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: MyoviaColors.chairProfonde,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Hero Banner: « Vous êtes blessé ? » ──────────────────
                  Carte(
                    onTap: () => context.go(RouteNames.modele3d),
                    padding: const EdgeInsets.all(18),
                    child: Stack(
                      children: [
                        // Soft circular background glow
                        Positioned(
                          right: -10,
                          top: -10,
                          child: Container(
                            width: 170,
                            height: 170,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  MyoviaColors.chair.withValues(alpha: 0.22),
                                  MyoviaColors.dusk.withValues(alpha: 0.10),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),

                        Row(
                          children: [
                            // Left text & CTA
                            Expanded(
                              flex: 11,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Vous êtes\nblessé ?',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: MyoviaColors.midnight,
                                      height: 1.15,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Sélectionnez la zone sur le\ncorps 3D',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: MyoviaColors.texteSecondaire,
                                      height: 1.3,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: MyoviaColors.chair,
                                      borderRadius: BorderRadius.circular(999),
                                      boxShadow: [
                                        BoxShadow(
                                          color: MyoviaColors.chair.withValues(alpha: 0.35),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: const Text(
                                      'Modèle 3D',
                                      style: TextStyle(
                                        color: MyoviaColors.blanc,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Right anatomical illustration + target pin
                            Expanded(
                              flex: 9,
                              child: SizedBox(
                                height: 160,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: Image.asset(
                                        'assets/images/human_3d_front.jpg',
                                        height: 155,
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, __, ___) => Icon(
                                          Icons.accessibility_new_rounded,
                                          size: 140,
                                          color: MyoviaColors.chair.withValues(alpha: 0.85),
                                        ),
                                      ),
                                    ),
                                    // Target pin badge
                                    Positioned(
                                      bottom: 22,
                                      right: 0,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: MyoviaColors.midnight,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: const Text(
                                          'Tibialis_anterior_muscle ✓',
                                          style: TextStyle(
                                            color: MyoviaColors.blanc,
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Section: Suivis en cours ──────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Suivis en cours',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: MyoviaColors.midnight,
                        ),
                      ),
                      if (actifs.isNotEmpty)
                        InkWell(
                          onTap: () => context.push(RouteNames.traitements),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                            child: Text(
                              'Tout voir',
                              style: TextStyle(
                                color: MyoviaColors.chairProfonde,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Side-by-side cards or clean empty state
                  if (actifs.isEmpty)
                    Carte(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: const BoxDecoration(
                                  color: MyoviaColors.chairClair,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.assignment_outlined,
                                    color: MyoviaColors.chair, size: 20),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text(
                                  'Aucun suivi en cours',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: MyoviaColors.midnight,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Sélectionnez une zone sur le modèle 3D pour démarrer votre premier protocole de rééducation.',
                            style: TextStyle(
                              fontSize: 12,
                              color: MyoviaColors.texteSecondaire,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            height: 38,
                            child: FilledButton.icon(
                              onPressed: () => context.go(RouteNames.modele3d),
                              style: FilledButton.styleFrom(
                                backgroundColor: MyoviaColors.chair,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                              ),
                              icon: const Icon(Icons.add_rounded, size: 16),
                              label: const Text('Lancer un diagnostic',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: _carteSuiviApercu(
                            context,
                            jour: actifs[0].jourActuel,
                            duree: actifs[0].dureeJours,
                            zone: actifs[0].zoneNom,
                            // Statut neutre : aucune donnee ne permet de dire
                            // que le suivi est "en amelioration".
                            statut: 'En cours',
                            statutCouleur: MyoviaColors.chair,
                            suiviId: actifs[0].id,
                          ),
                        ),
                        if (actifs.length > 1) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: _carteSuiviApercu(
                              context,
                              jour: actifs[1].jourActuel,
                              duree: actifs[1].dureeJours,
                              zone: actifs[1].zoneNom,
                              statut: 'En cours',
                              statutCouleur: MyoviaColors.dusk,
                              suiviId: actifs[1].id,
                            ),
                          ),
                        ],
                      ],
                    ),

                  const SizedBox(height: 24),

                  // ── Section: Historique des blessures ─────────────────────
                  const Text(
                    'Historique des blessures',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: MyoviaColors.midnight,
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (diagnostics.isEmpty && listeSuivis.isEmpty)
                    Carte(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: MyoviaColors.os.withValues(alpha: 0.5),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.history_rounded,
                                color: MyoviaColors.midnight, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Aucune blessure passée',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: MyoviaColors.midnight,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Vos bilans et diagnostics terminés seront conservés ici.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: MyoviaColors.texteSecondaire,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Builder(
                      builder: (context) {
                        final dernierDiag = diagnostics.isNotEmpty ? diagnostics.first : null;
                        final titre = dernierDiag?.hypothese ?? listeSuivis.first.titre;
                        final date = dernierDiag != null
                            ? DateFormat('d MMM', 'fr_FR').format(dernierDiag.creeLe)
                            : 'Récemment';
                        final estResolu = dernierDiag == null && listeSuivis.first.resolu;

                        return Carte(
                          onTap: () => context.push(RouteNames.historiqueMedical),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      titre,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: MyoviaColors.midnight,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Évalué le $date',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: MyoviaColors.texteSecondaire,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: estResolu ? MyoviaColors.duskClair : MyoviaColors.chairClair,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  estResolu ? 'Résolu' : 'En cours',
                                  style: TextStyle(
                                    color: estResolu ? MyoviaColors.midnight : MyoviaColors.chairProfonde,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                  const SizedBox(height: 20),
                ],
              ),
            ),

            // Floating bottom bar
            const BarreInferieure(ongletActif: 0),
          ],
        ),
      ),
    );
  }

  Widget _carteSuiviApercu(
    BuildContext context, {
    required int jour,
    required int duree,
    required String zone,
    required String statut,
    required Color statutCouleur,
    required String? suiviId,
  }) {
    return Carte(
      onTap: () {
        if (suiviId != null && suiviId.isNotEmpty) {
          context.push('/traitements/jour/$suiviId');
        } else {
          context.push(RouteNames.traitements);
        }
      },
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$jour',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: MyoviaColors.midnight,
                  height: 1.0,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'SUR $duree',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: MyoviaColors.texteSecondaire,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            zone,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: MyoviaColors.midnight,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            statut,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: statutCouleur,
            ),
          ),
          const SizedBox(height: 12),
          // Progression sur la vraie duree du suivi (5 a 21 jours selon l'IA),
          // et non plus toujours 15 points.
          ProgressionJours(dureeJours: duree, joursFaits: jour, hauteur: 6),
        ],
      ),
    );
  }

  Widget _boutonRond({required IconData icone, required VoidCallback onTap}) {
    return Material(
      color: MyoviaColors.blanc,
      shape: const CircleBorder(
        side: BorderSide(color: MyoviaColors.os, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icone, color: MyoviaColors.midnight, size: 22),
        ),
      ),
    );
  }
}
