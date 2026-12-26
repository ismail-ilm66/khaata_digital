import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_tokens.dart';
import '../theme/context_x.dart';
import 'ambient_background.dart';
import 'app_icons.dart';
import 'glass_nav_bar.dart';
import 'pressable.dart';
import 'fit_end.dart';

/// The system bars' icons for a [dark] or light page: icon brightness
/// only. The app draws behind the bars (edge to edge); setting their
/// colours (as `SystemUiOverlayStyle.dark` does for the navigation bar)
/// calls window APIs Android 15 deprecates (DECISIONS #174).
SystemUiOverlayStyle systemBarsFor({required bool dark}) =>
    SystemUiOverlayStyle(
      // iOS reads the bar's background; Android, its icons.
      statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      systemNavigationBarIconBrightness: dark
          ? Brightness.light
          : Brightness.dark,
    );

/// The layout every page uses: a large title that scrolls away with the
/// content over the ambient background, and bottom padding that clears the
/// floating glass nav bar when the page sits under it.
///
/// Pages are opaque so push/pop transitions never show the page beneath.
class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    required this.title,
    required this.slivers,
    this.subtitle,
    this.trailing,
    this.bottom,
    this.onRefresh,
    this.fitTitle = false,
    this.controller,
  });

  final String title;
  final String? subtitle;

  /// Action shown beside the title (e.g. a search or settings button).
  final Widget? trailing;
  final List<Widget> slivers;

  /// Pinned under the content (a page's main action, e.g. "Import").
  final Widget? bottom;

  /// Enables pull-to-refresh.
  final Future<void> Function()? onRefresh;

  /// The title stays on one line, shrinking to fit (Home's month).
  final bool fitTitle;

  /// For a page that scrolls itself (Home back to the top to arrange).
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final Widget list = CustomScrollView(
      controller: controller,
      physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: PageHeader(
            title: title,
            subtitle: subtitle,
            trailing: trailing,
            fitTitle: fitTitle,
          ),
        ),
        ...slivers,
        SliverPadding(
          padding: EdgeInsets.only(
            bottom: bottom == null
                ? GlassNavBar.clearance(context)
                : AppSpacing.l,
          ),
        ),
      ],
    );
    final scroll = onRefresh == null
        ? list
        : RefreshIndicator(onRefresh: onRefresh!, child: list);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: systemBarsFor(dark: dark),
      child: Scaffold(
        body: AmbientBackground(
          child: SafeArea(
            bottom: bottom != null,
            child: bottom == null
                ? scroll
                : Column(
                    children: [
                      Expanded(child: scroll),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.page,
                          AppSpacing.s,
                          AppSpacing.page,
                          AppSpacing.l,
                        ),
                        child: bottom,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.fitTitle = false,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool fitTitle;

  @override
  Widget build(BuildContext context) {
    final canPop = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Text(subtitle!, style: context.text.bodySmall),
          ),
        if (fitTitle)
          ShrinkToFit(
            alignment: AlignmentDirectional.centerStart,
            child: Text(title, maxLines: 1, style: context.text.headlineLarge),
          )
        else
          WordSafeText(title, style: context.text.headlineLarge!),
      ],
    );

    // Pushed pages: back and the actions share a top bar, the title sits
    // under it. Tab pages have no back, so the actions join the title row.
    if (canPop) {
      return Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.page,
          AppSpacing.xs,
          AppSpacing.page,
          AppSpacing.l,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [const HeaderBackButton(), const Spacer(), ?trailing],
            ),
            const SizedBox(height: AppSpacing.m),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs),
              child: heading,
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.page + AppSpacing.xs,
        AppSpacing.xl,
        AppSpacing.page,
        AppSpacing.l,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: heading),
          ?trailing,
        ],
      ),
    );
  }
}

/// The round back button at the start of a pushed page's top bar.
class HeaderBackButton extends StatelessWidget {
  const HeaderBackButton({super.key});

  @override
  Widget build(BuildContext context) => Pressable(
    scale: 0.92,
    child: IconButton.filledTonal(
      onPressed: () => Navigator.maybePop(context),
      style: IconButton.styleFrom(backgroundColor: context.colors.surface),
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      icon: DirectionalIcon(AppIcons.back, size: 18, color: context.colors.ink),
    ),
  );
}

/// A round icon button for a page header: a quiet surface disc, or the
/// brand-filled [primary] one for the page's main action (usually "add").
class HeaderButton extends StatelessWidget {
  const HeaderButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.primary = false,
    this.selected = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool primary;

  /// A quiet button that is switched on (e.g. a custom range in use).
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      scale: 0.92,
      child: primary
          ? IconButton.filled(
              tooltip: tooltip,
              onPressed: onPressed,
              icon: Icon(icon),
            )
          : IconButton.filledTonal(
              tooltip: tooltip,
              isSelected: selected,
              onPressed: onPressed,
              style: IconButton.styleFrom(
                backgroundColor: selected
                    ? c.brand.withValues(alpha: 0.14)
                    : c.surface,
              ),
              icon: Icon(icon, color: c.ink, size: 20),
            ),
    );
  }
}
