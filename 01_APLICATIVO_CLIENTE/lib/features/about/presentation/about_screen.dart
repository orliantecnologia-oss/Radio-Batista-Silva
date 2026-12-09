import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/design_system/components/brand_logo.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/tokens/app_typography.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.chevronLeft),
          onPressed: () => context.pop(),
        ),
        title: const Text('Institucional'),
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(AppSpacing.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: RadioBrandLogo(isCompact: true),
              ),
            ),
            SizedBox(height: AppSpacing.md),
            _InfoSection(
              icon: LucideIcons.radio,
              title: 'Sobre a Rádio Batista Silva',
              body:
                  'A Rádio Batista Silva — SEM CENSURA é a emissora digital oficial integrada ao ecossistema de comunicação do Blog Batista Silva, com transmissão contínua 24 horas, informação, música e conexão.',
            ),
            SizedBox(height: AppSpacing.md),
            _InfoSection(
              icon: LucideIcons.newspaper,
              title: 'Portal Blog Batista Silva',
              body:
                  'As notícias publicadas no aplicativo são sincronizadas com o portal editorial Blog Batista Silva (blogbatistasilva.com), preservando a independência jornalística e a credibilidade da cobertura regional.',
            ),
            SizedBox(height: AppSpacing.md),
            _InfoSection(
              icon: LucideIcons.mail,
              title: 'Contato & Comercial',
              body:
                  'Redação e parcerias: contato@blogbatistasilva.com\nAnúncios, patrocínios de programas e pautas da comunidade.',
            ),
            SizedBox(height: AppSpacing.md),
            _InfoSection(
              icon: LucideIcons.shieldCheck,
              title: 'Privacidade e Termos de Uso',
              body:
                  'O acesso à rádio, aos podcasts e às notícias é público e não exige cadastro obrigatório. Preferências locais e downloads ficam armazenados com segurança apenas no seu dispositivo, em conformidade com a LGPD.',
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.secondaryBackground,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primaryBlue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.heading3.copyWith(fontSize: 15),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.navy.withValues(alpha: 0.85),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
