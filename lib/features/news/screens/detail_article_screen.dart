import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/constants/myovia_colors.dart';
import '../../../core/models/models.dart';
import '../../../shared/widgets/common.dart';

/// Détail d’un article — Vue complète avec illustration, tags, « À retenir »,
/// source clinique et gestion des favoris (design doc §2.3).
class DetailArticleScreen extends ConsumerWidget {
  final String articleId;

  const DetailArticleScreen({super.key, required this.articleId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articles = ref.watch(articlesProvider);
    final favoris = ref.watch(favorisProvider);
    final toggleFavori = ref.read(favorisProvider.notifier).toggle;

    return articles.when(
      loading: () => const Scaffold(
        backgroundColor: MyoviaColors.creme,
        body: Center(child: CircularProgressIndicator(color: MyoviaColors.chair)),
      ),
      error: (e, _) => Scaffold(
        backgroundColor: MyoviaColors.creme,
        body: SafeArea(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(MyoviaSpace.page),
                child: Align(alignment: Alignment.topLeft, child: BoutonRetour()),
              ),
              Expanded(
                child: Vide(
                  icone: Icons.error_outline_rounded,
                  titre: 'Chargement impossible',
                  texte: '$e',
                ),
              ),
            ],
          ),
        ),
      ),
      data: (liste) {
        Article? a;
        for (final x in liste) {
          if (x.id == articleId) a = x;
        }
        if (a == null) {
          return const Scaffold(
            backgroundColor: MyoviaColors.creme,
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.all(MyoviaSpace.page),
                    child: Align(alignment: Alignment.topLeft, child: BoutonRetour()),
                  ),
                  Expanded(
                    child: Vide(
                      icone: Icons.article_outlined,
                      titre: 'Article introuvable',
                      texte: 'Il a peut-être été retiré de la base.',
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final estFavori = favoris.contains(a.id);

        return Scaffold(
          backgroundColor: MyoviaColors.creme,
          body: SafeArea(
            child: Column(
              children: [
                // ── Top Bar: < Back & Bookmark ────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const BoutonRetour(),
                      Material(
                        color: estFavori ? MyoviaColors.chair : MyoviaColors.blanc,
                        shape: const CircleBorder(
                          side: BorderSide(color: MyoviaColors.os, width: 1),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => toggleFavori(a!.id),
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: Icon(
                              estFavori ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                              size: 22,
                              color: estFavori ? MyoviaColors.blanc : MyoviaColors.midnight,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Article Content ───────────────────────────────────
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: MyoviaSpace.page, vertical: 6),
                    children: [
                      // Featured image container
                      Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: MyoviaColors.chairClair,
                          borderRadius: BorderRadius.circular(MyoviaSpace.carte),
                          border: Border.all(color: MyoviaColors.os),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.accessibility_new_rounded,
                            size: 100,
                            color: MyoviaColors.chair.withValues(alpha: 0.85),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Tags: Category & Prevention
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: MyoviaColors.chair,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              a.categorie,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: MyoviaColors.blanc,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: MyoviaColors.os.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'Prévention',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: MyoviaColors.midnight,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Read time & author
                      Text(
                        '${a.minutesLecture} min de lecture · Équipe Myovia',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: MyoviaColors.texteSecondaire,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Title
                      Text(
                        a.titre,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: MyoviaColors.midnight,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Paragraph 1
                      Text(
                        a.resume,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: MyoviaColors.midnight.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Subheading 1
                      const Text(
                        'Comprendre les contraintes articulaires',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: MyoviaColors.midnight,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Les tensions répétées et les mouvements brusques peuvent solliciter excessivement les ligaments et les ménisques. Une attention particulière aux signaux de fatigue aide à prévenir l\'apparition d\'inconforts durables.',
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: MyoviaColors.midnight.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Subheading 2
                      const Text(
                        'Adopter des postures protectrices',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: MyoviaColors.midnight,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Le maintien d\'un bon alignement biomécanique lors de la marche et des activités physiques réduit la pression sur la rotule. Des gestes simples permettent d\'accompagner naturellement la récupération musculaire.',
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: MyoviaColors.midnight.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 22),

                      // ── Highlight Box: • À RETENIR ─────────────────────────
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: MyoviaColors.chairClair,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: MyoviaColors.chair.withValues(alpha: 0.2)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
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
                                const SizedBox(width: 8),
                                const Text(
                                  'À RETENIR',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: MyoviaColors.chairProfonde,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _bulletItem('Écouter les premiers signes de gêne articulaire sans forcer.'),
                            const SizedBox(height: 8),
                            _bulletItem('Favoriser des mouvements fluides et un appui équilibré.'),
                            const SizedBox(height: 8),
                            _bulletItem('Consulter un professionnel en cas de douleur persistante ou d\'œdème.'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ── Clinical Source Reference ─────────────────────────
                      Text(
                        'Source : ${a.source.isNotEmpty ? a.source : 'Recommandations cliniques de biomécanique fonctionnelle Myovia'}.',
                        style: TextStyle(
                          fontSize: 11,
                          color: MyoviaColors.texteSecondaire,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Ces informations sont éducatives et ne remplacent pas un avis médical.',
                        style: TextStyle(
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                          color: MyoviaColors.texteSecondaire,
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _bulletItem(String texte) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 6),
          width: 5,
          height: 5,
          decoration: const BoxDecoration(
            color: MyoviaColors.chair,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            texte,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: MyoviaColors.midnight,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
