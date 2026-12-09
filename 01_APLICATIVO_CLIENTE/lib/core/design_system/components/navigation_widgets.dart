import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../providers/app_session_provider.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'brand_logo.dart';
import 'buttons.dart';
import 'player_widgets.dart';

class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.actionLabel = 'Ver todos',
    this.onActionTap,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTypography.heading2.copyWith(fontSize: 18),
          ),
        ),
        if (actionLabel != null && onActionTap != null)
          AppPressable(
            semanticLabel: actionLabel,
            minSize: AppDimensions.minTapTarget,
            onTap: onActionTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    actionLabel!,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.primaryBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    LucideIcons.chevronRight,
                    size: 16,
                    color: AppColors.primaryBlue,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      semanticLabel: 'Filtrar por $label',
      minSize: 40,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryBlue : AppColors.secondaryBackground,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: selected ? AppColors.primaryBlue : AppColors.borderGray,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: selected ? AppColors.white : AppColors.navy,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class AppShellScaffold extends ConsumerWidget {
  const AppShellScaffold({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  static final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  void _onSelectIndex(int index) {
    HapticFeedback.lightImpact();
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 720;
    final currentIndex = navigationShell.currentIndex;

    return Scaffold(
      key: scaffoldKey,
      drawer: const _AppMainDrawer(),
      body: Row(
        children: [
          if (isWide)
            NavigationRail(
              selectedIndex: currentIndex,
              onDestinationSelected: _onSelectIndex,
              backgroundColor: AppColors.white,
              indicatorColor: AppColors.softBlueTint,
              labelType: NavigationRailLabelType.all,
              leading: const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: RadioBrandLogo(isCompact: true, showSlogan: false),
              ),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(LucideIcons.house),
                  label: Text('Início'),
                ),
                NavigationRailDestination(
                  icon: Icon(LucideIcons.radio),
                  label: Text('Rádio'),
                ),
                NavigationRailDestination(
                  icon: Icon(LucideIcons.headphones),
                  label: Text('Podcasts'),
                ),
                NavigationRailDestination(
                  icon: Icon(LucideIcons.newspaper),
                  label: Text('Notícias'),
                ),
              ],
            ),
          Expanded(
            child: Column(
              children: [
                Expanded(child: navigationShell),
                if (currentIndex != 1) const PersistentMiniPlayer(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : _AppBottomNavBar(
              currentIndex: currentIndex,
              onTap: _onSelectIndex,
            ),
    );
  }
}

class _AppBottomNavBar extends StatelessWidget {
  const _AppBottomNavBar({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom;
    const items = [
      (icon: LucideIcons.house, label: 'Início'),
      (icon: LucideIcons.radio, label: 'Rádio'),
      (icon: LucideIcons.headphones, label: 'Podcasts'),
      (icon: LucideIcons.newspaper, label: 'Notícias'),
    ];

    return Container(
      padding: EdgeInsets.only(bottom: bottomPadding),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.borderGray)),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 18,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        height: AppDimensions.bottomNavHeight,
        child: Row(
          children: List.generate(items.length, (index) {
            final item = items[index];
            final selected = index == currentIndex;
            final color = selected ? AppColors.primaryBlue : AppColors.textGray;
            return Expanded(
              child: Semantics(
                button: true,
                selected: selected,
                label: item.label,
                child: InkWell(
                  onTap: () => onTap(index),
                  splashColor: AppColors.softBlueTint,
                  highlightColor: Colors.transparent,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.softBlueTint
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Icon(item.icon, color: color, size: 21),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color: color,
                          fontSize: 11.5,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _AppMainDrawer extends ConsumerWidget {
  const _AppMainDrawer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(appSessionProvider);

    return Drawer(
      backgroundColor: AppColors.white,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: const BoxDecoration(
                color: AppColors.secondaryBackground,
                border: Border(bottom: BorderSide(color: AppColors.borderGray)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const RadioBrandLogo(isCompact: true),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    session.isLoggedIn
                        ? 'Conectado como ${session.userEmail}'
                        : 'Acesso público • Sem cadastro obrigatório',
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.sm,
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.sm,
                      AppSpacing.xs,
                      AppSpacing.sm,
                      AppSpacing.xs,
                    ),
                    child: Text(
                      'CONTEÚDO & PROGRAMAÇÃO',
                      style: AppTypography.caption.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  _DrawerItem(
                    icon: LucideIcons.calendarDays,
                    title: 'Grade de Programação',
                    subtitle: 'Transmissão 24 horas',
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/schedule');
                    },
                  ),
                  _DrawerItem(
                    icon: LucideIcons.download,
                    title: 'Downloads Offline',
                    subtitle: 'Episódios salvos no dispositivo',
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/downloads');
                    },
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
                    child: Divider(height: 1),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.sm,
                      AppSpacing.xs,
                      AppSpacing.sm,
                      AppSpacing.xs,
                    ),
                    child: Text(
                      'INSTITUCIONAL & CONTA',
                      style: AppTypography.caption.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  _DrawerItem(
                    icon: LucideIcons.info,
                    title: 'Sobre a Rádio & Blog',
                    subtitle: 'Rádio Batista Silva e Blog Batista Silva',
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/about');
                    },
                  ),
                  _DrawerItem(
                    icon: LucideIcons.logIn,
                    title: session.isLoggedIn ? 'Gerenciar conta' : 'Entrar na conta',
                    subtitle: session.isLoggedIn
                        ? 'Preferências e notificações'
                        : 'Opcional para salvar favoritos',
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/login');
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                'Rádio Batista Silva — SEM CENSURA\nVersão Protótipo 1.0.0',
                textAlign: TextAlign.center,
                style: AppTypography.caption,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.softBlueTint,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Icon(icon, color: AppColors.primaryBlue, size: 20),
      ),
      title: Text(title, style: AppTypography.heading3.copyWith(fontSize: 15)),
      subtitle: Text(subtitle, style: AppTypography.caption),
      trailing: const Icon(LucideIcons.chevronRight, size: 18, color: AppColors.textGray),
      onTap: onTap,
    );
  }
}
