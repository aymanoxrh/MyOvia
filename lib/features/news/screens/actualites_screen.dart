import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/constants/myovia_colors.dart';
import '../../../core/models/models.dart';
import '../../../shared/widgets/bottom_bar.dart';
import '../../../shared/widgets/common.dart';

/// Actualités — Conseils cliniques & guides de rééducation fonctionnelle (design doc §2.3).
class ActualitesScreen extends ConsumerStatefulWidget {
  final String initialQuery;

  const ActualitesScreen({super.key, this.initialQuery = ''});

  @override
  ConsumerState<ActualitesScreen> createState() => _ActualitesScreenState();
}

class _ActualitesScreenState extends ConsumerState<ActualitesScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _categorie = 'Tous';
  String _recherche = '';
  bool _favorisSeuls = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialQuery.isNotEmpty
        ? widget.initialQuery
        : ref.read(actualitesRechercheProvider);
    if (initial.isNotEmpty) {
      _recherche = initial;
      _searchCtrl.text = initial;
    }
  }

  @override
  void didUpdateWidget(covariant ActualitesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialQuery != oldWidget.initialQuery &&
        widget.initialQuery.isNotEmpty) {
      setState(() {
        _recherche = widget.initialQuery;
        _searchCtrl.text = widget.initialQuery;
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  static const _categories = [
    'Tous',
    'Genou',
    'Épaule',
    'Cheville',
    'Dos',
    'Cuisse',
    'Mollet',
    'Coude',
    'Récupération',
  ];

  @override
  Widget build(BuildContext context) {
    final articles = ref.watch(articlesProvider);
    final favoris = ref.watch(favorisProvider);

    return Scaffold(
      backgroundColor: MyoviaColors.creme,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Top Header ────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Spacer(),
                      Material(
                        color: _favorisSeuls ? MyoviaColors.chair : MyoviaColors.blanc,
                        shape: const CircleBorder(
                          side: BorderSide(color: MyoviaColors.os, width: 1),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => setState(() => _favorisSeuls = !_favorisSeuls),
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: Icon(
                              _favorisSeuls ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                              size: 22,
                              color: _favorisSeuls ? MyoviaColors.blanc : MyoviaColors.midnight,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Title & Subtitle
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Actualités', style: MyoviaText.titreEcran(context)),
                      const SizedBox(height: 4),
                      Text(
                        'Conseils cliniques & guides de rééducation fonctionnelle',
                        style: TextStyle(
                          fontSize: 13,
                          color: MyoviaColors.texteSecondaire,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Search Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    decoration: BoxDecoration(
                      color: MyoviaColors.blanc,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: MyoviaColors.os),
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
                            controller: _searchCtrl,
                            onChanged: (v) {
                              setState(() => _recherche = v);
                              ref.read(actualitesRechercheProvider.notifier).state = v;
                            },
                            style: const TextStyle(fontSize: 13, color: MyoviaColors.midnight),
                            decoration: InputDecoration(
                              hintText: 'Rechercher dans nos articles',
                              hintStyle: TextStyle(
                                fontSize: 13,
                                color: MyoviaColors.texteSecondaire.withValues(alpha: 0.7),
                              ),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        if (_recherche.isNotEmpty)
                          IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _recherche = '');
                              ref.read(actualitesRechercheProvider.notifier).state = '';
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: MyoviaColors.texteSecondaire,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Filter Categories Chips
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page),
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final cat = _categories[i];
                      final actif = _categorie == cat;
                      return InkWell(
                        onTap: () => setState(() => _categorie = cat),
                        borderRadius: BorderRadius.circular(999),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: actif ? MyoviaColors.chair : MyoviaColors.blanc,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: actif ? MyoviaColors.chair : MyoviaColors.os,
                            ),
                          ),
                          child: Text(
                            cat,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: actif ? FontWeight.w700 : FontWeight.w500,
                              color: actif ? MyoviaColors.blanc : MyoviaColors.midnight,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),

                // Articles List
                Expanded(
                  child: articles.when(
                    loading: () => const Center(
                      child: CircularProgressIndicator(color: MyoviaColors.chair),
                    ),
                    error: (e, _) => Vide(
                      icone: Icons.error_outline_rounded,
                      titre: 'Chargement impossible',
                      texte: '$e',
                    ),
                    data: (liste) {
                      var filtres = liste.where((a) {
                        final catOk = _categorie == 'Tous' || a.categorie == _categorie;
                        final q = _recherche.trim().toLowerCase();
                        final recOk = q.isEmpty ||
                            a.titre.toLowerCase().contains(q) ||
                            a.resume.toLowerCase().contains(q) ||
                            a.categorie.toLowerCase().contains(q) ||
                            a.contenu.toLowerCase().contains(q);
                        final favOk = !_favorisSeuls || favoris.contains(a.id);
                        return catOk && recOk && favOk;
                      }).toList();

                      final featured = filtres.isNotEmpty ? filtres.first : null;
                      final recommended = filtres.length > 1 ? filtres.sublist(1) : <Article>[];

                      return RefreshIndicator(
                        color: MyoviaColors.chair,
                        onRefresh: () async => ref.invalidate(articlesProvider),
                        child: ListView(
                          padding: const EdgeInsets.only(
                            left: MyoviaSpace.page,
                            right: MyoviaSpace.page,
                            bottom: 110,
                          ),
                          children: [
                            // ── Featured Big Article Card ───────────────
                            if (featured != null)
                              Carte(
                                onTap: () => context.push('/actualites/${featured.id}'),
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      height: 160,
                                      decoration: BoxDecoration(
                                        color: MyoviaColors.chairClair,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Center(
                                        child: Icon(
                                          Icons.accessibility_new_rounded,
                                          size: 80,
                                          color: MyoviaColors.chair.withValues(alpha: 0.8),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      featured.titre,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                        color: MyoviaColors.midnight,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      featured.resume,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: MyoviaColors.texteSecondaire,
                                        height: 1.35,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'Équipe Myovia',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: MyoviaColors.chairProfonde,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: MyoviaColors.creme,
                                            shape: BoxShape.circle,
                                            border: Border.all(color: MyoviaColors.os),
                                          ),
                                          child: const Icon(
                                            Icons.chevron_right_rounded,
                                            size: 16,
                                            color: MyoviaColors.chair,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                            const SizedBox(height: 20),

                            // ── Section: Articles recommandés ───────────
                            const Text(
                              'Articles recommandés',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: MyoviaColors.midnight,
                              ),
                            ),
                            const SizedBox(height: 12),

                            if (recommended.isEmpty && featured == null)
                              const Padding(
                                padding: EdgeInsets.all(24.0),
                                child: Center(
                                  child: Text('Aucun article trouvé.'),
                                ),
                              )
                            else
                              ...recommended.map((a) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Carte(
                                      onTap: () => context.push('/actualites/${a.id}'),
                                      padding: const EdgeInsets.all(14),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 72,
                                            height: 72,
                                            decoration: BoxDecoration(
                                              color: MyoviaColors.duskClair,
                                              borderRadius: BorderRadius.circular(14),
                                            ),
                                            child: const Icon(
                                              Icons.healing_rounded,
                                              size: 32,
                                              color: MyoviaColors.midnight,
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  a.titre,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w700,
                                                    color: MyoviaColors.midnight,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  a.resume,
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 11.5,
                                                    color: MyoviaColors.texteSecondaire,
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                                const Text(
                                                  'Équipe Myovia',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                    color: MyoviaColors.chairProfonde,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            // Floating bottom bar (Tab 2: Actualités active)
            const BarreInferieure(ongletActif: 2),
          ],
        ),
      ),
    );
  }
}
