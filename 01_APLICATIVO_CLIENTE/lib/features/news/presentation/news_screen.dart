import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/data/prototype_seed_data.dart';
import '../../../core/design_system/components/buttons.dart';
import '../../../core/design_system/components/feedback_widgets.dart';
import '../../../core/design_system/components/illustrations.dart';
import '../../../core/design_system/components/navigation_widgets.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';
import '../../../core/domain/models.dart';

/// TELA 06 — NOTÍCIAS
/// Faithful to reference: "Notícias" + RSS icon, "● Blog Batista Silva",
/// Featured landscape card ("As principais notícias, sem censura", 05/12/2026, 12.5k),
/// category chips ("Política", "Cotidiano", "Negócios", "Esporte"), news list.
class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  String _selectedCategory = 'Política';
  bool _hasInteractedWithFilter = false;
  bool _isRefreshing = false;

  Future<void> _handleRefresh() async {
    setState(() => _isRefreshing = true);
    await Future<void>.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;
    setState(() => _isRefreshing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Feed do Blog Batista Silva atualizado.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final featured = PrototypeSeedData.articles.firstWhere(
      (a) => a.isFeatured,
      orElse: () => PrototypeSeedData.articles.first,
    );

    final nonFeatured =
        PrototypeSeedData.articles.where((a) => !a.isFeatured).toList();

    // On initial render, show the exact reference items ("Obras avançam..." & "Esporte movimenta...").
    // Once user taps a category chip, filter strictly by that category.
    final visibleArticles = !_hasInteractedWithFilter
        ? nonFeatured.take(2).toList()
        : nonFeatured
            .where((a) => a.category == _selectedCategory)
            .toList();

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primaryBlue,
          onRefresh: _handleRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.md,
              AppSpacing.screenPadding,
              AppSpacing.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Notícias',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.heading1,
                      ),
                    ),
                    AppIconButton(
                      icon: LucideIcons.rss,
                      semanticLabel: 'Atualizar notícias do Blog Batista Silva',
                      color: AppColors.primaryBlue,
                      onPressed: _handleRefresh,
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                // 2. Editorial Badge: Blog Batista Silva
                Row(
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryBlue,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Blog Batista Silva',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body.copyWith(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // 3. Featured News Card
                _FeaturedNewsHeroCard(
                  article: featured,
                  onTap: () => context.push('/news/${featured.id}'),
                ),
                const SizedBox(height: AppSpacing.md),

                // 4. Category Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: PrototypeSeedData.newsCategories.map((cat) {
                      return Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.xs),
                        child: CategoryChip(
                          label: cat,
                          selected: _selectedCategory == cat,
                          onTap: () {
                            setState(() {
                              _selectedCategory = cat;
                              _hasInteractedWithFilter = true;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // 5. News List
                if (_isRefreshing)
                  const AppSkeletonList(itemCount: 2)
                else if (visibleArticles.isEmpty)
                  AppEmptyState(
                    icon: LucideIcons.newspaper,
                    title: 'Sem matérias nesta categoria',
                    message:
                        'Novas publicações do Blog Batista Silva aparecerão aqui.',
                    actionLabel: 'Ver Política',
                    onAction: () => setState(() {
                      _selectedCategory = 'Política';
                      _hasInteractedWithFilter = false;
                    }),
                  )
                else
                  ...visibleArticles.map(
                    (article) => _NewsListTile(
                      article: article,
                      onTap: () => context.push('/news/${article.id}'),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeaturedNewsHeroCard extends StatelessWidget {
  const _FeaturedNewsHeroCard({
    required this.article,
    required this.onTap,
  });

  final NewsArticle article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 190,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            EditorialIllustration(
              slot: article.illustration,
              imageUrl: article.imageUrl,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.35),
                    AppColors.navy.withValues(alpha: 0.90),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.heading2.copyWith(
                      color: AppColors.white,
                      fontSize: 20,
                      height: 1.18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            LucideIcons.calendar,
                            size: 14,
                            color: AppColors.white,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            article.publishedDate,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.white.withValues(alpha: 0.92),
                            ).tabular,
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            LucideIcons.eye,
                            size: 14,
                            color: AppColors.white,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            article.viewsLabel,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.white.withValues(alpha: 0.92),
                            ).tabular,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewsListTile extends StatelessWidget {
  const _NewsListTile({
    required this.article,
    required this.onTap,
  });

  final NewsArticle article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.borderGray),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 102,
              height: 76,
              child: EditorialIllustration(
                slot: article.illustration,
                imageUrl: article.imageUrl,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.heading3.copyWith(
                      fontSize: 14.5,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            LucideIcons.calendar,
                            size: 13,
                            color: AppColors.textGray,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              article.publishedDate,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption.tabular,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            LucideIcons.eye,
                            size: 13,
                            color: AppColors.textGray,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              article.viewsLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption.tabular,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
