import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/data/prototype_seed_data.dart';
import '../../../core/design_system/components/buttons.dart';
import '../../../core/design_system/components/illustrations.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';

/// News Reading Screen (PRD 8.5 & 9.8).
class NewsDetailScreen extends StatelessWidget {
  const NewsDetailScreen({super.key, required this.articleId});

  final String articleId;

  @override
  Widget build(BuildContext context) {
    final article = PrototypeSeedData.articles.firstWhere(
      (a) => a.id == articleId,
      orElse: () => PrototypeSeedData.articles.first,
    );

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.chevronLeft),
          onPressed: () => context.pop(),
        ),
        title: Text(article.sourceName, style: AppTypography.heading3),
        actions: [
          IconButton(
            tooltip: 'Compartilhar notícia',
            icon: const Icon(LucideIcons.share2),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Link copiado: ${article.title}')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.softBlueTint,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                article.category,
                style: AppTypography.caption.copyWith(
                  color: AppColors.primaryBlue,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(article.title, style: AppTypography.heading1),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                const Icon(
                  LucideIcons.calendar,
                  size: 14,
                  color: AppColors.textGray,
                ),
                const SizedBox(width: 6),
                Text(
                  article.publishedDate,
                  style: AppTypography.caption.tabular,
                ),
                const SizedBox(width: AppSpacing.md),
                const Icon(
                  LucideIcons.eye,
                  size: 14,
                  color: AppColors.textGray,
                ),
                const SizedBox(width: 6),
                Text(
                  '${article.viewsLabel} visualizações',
                  style: AppTypography.caption.tabular,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 200,
              width: double.infinity,
              child: EditorialIllustration(
                slot: article.illustration,
                imageUrl: article.imageUrl,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              article.summary,
              style: AppTypography.bodyLarge.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ...article.content.map(
              (paragraph) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Text(
                  paragraph,
                  style: AppTypography.body.copyWith(
                    fontSize: 15,
                    height: 1.6,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppSecondaryButton(
              label: 'Ler matéria original no Blog Batista Silva',
              leading: const Icon(
                LucideIcons.externalLink,
                size: 18,
                color: AppColors.primaryBlue,
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Portal: ${article.originalUrl}'),
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}
