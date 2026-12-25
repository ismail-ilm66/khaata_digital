import 'package:flutter/material.dart';

import '../feedback/haptics.dart';
import '../theme/app_tokens.dart';
import '../theme/context_x.dart';
import 'app_icons.dart';
import 'tinted_badge.dart';
import 'fit_end.dart';

/// A rounded surface that groups related content. Children are separated by
/// hairline dividers inset from the leading edge (iOS-style grouped list).
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.all(AppSpacing.l),
  });

  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadii.l),
        border: Border.all(color: c.line.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                indent: AppSpacing.l,
                color: c.line.withValues(alpha: 0.7),
              ),
            Padding(padding: padding, child: children[i]),
          ],
        ],
      ),
    );
  }
}

/// A row inside a [SurfaceCard]: tinted icon badge (or any [leading]),
/// title, optional subtitle and trailing widget; with [control], a
/// full-width control sits underneath. Tappable when [onTap] is given
/// (shows a chevron, after the trailing value if there is one).
class SettingTile extends StatelessWidget {
  const SettingTile({
    super.key,
    this.icon,
    this.leading,
    required this.title,
    this.subtitle,
    this.subtitleColor,
    this.trailing,
    this.control,
    this.onTap,
    this.external = false,
  }) : assert(icon != null || leading != null, 'needs an icon or leading');

  final IconData? icon;

  /// In place of the icon badge (a category or account badge, size 32).
  final Widget? leading;
  final String title;
  final String? subtitle;

  /// For a subtitle that carries status (overdue, over budget).
  final Color? subtitleColor;
  final Widget? trailing;

  /// Full-width control shown under the title (e.g. a [SegmentedPicker]).
  final Widget? control;
  final VoidCallback? onTap;

  /// The tap leaves Kharcha (a store page): ↗ in place of the chevron.
  final bool external;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final row = Row(
      children: [
        leading ?? TintedBadge(icon: icon, size: 32),
        const SizedBox(width: AppSpacing.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.text.titleSmall),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: context.text.bodySmall!.copyWith(color: subtitleColor),
                ),
            ],
          ),
        ),
        if (trailing case final t?) FitEnd(fraction: 0.4, child: t),
        // Tappable rows say so, value or not ("4 ›", "PKR ›").
        if (onTap != null) ...[
          if (trailing != null) const SizedBox(width: AppSpacing.xs),
          if (external)
            Icon(AppIcons.external, size: 18, color: c.inkMuted)
          else
            DirectionalIcon(AppIcons.chevronRight, size: 16, color: c.inkMuted),
        ],
      ],
    );
    final content = control == null
        ? row
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              row,
              const SizedBox(height: AppSpacing.m),
              control!,
            ],
          );
    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.s),
      child: content,
    );
  }
}

/// A read-only fact inside a [SurfaceCard]: small muted label over a
/// prominent value (detail screens).
class InfoTile extends StatelessWidget {
  const InfoTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TintedBadge(icon: icon, size: 32),
        const SizedBox(width: AppSpacing.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: context.text.bodySmall),
              const SizedBox(height: 2),
              DefaultTextStyle.merge(
                style: context.text.bodyLarge,
                child: value,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A labelled figure for summary rows (Income / Spent / Left).
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.onTap,
    this.onInfo,
    this.infoLabel,
  });

  final String label;
  final Widget value;

  /// Shows an ⓘ after the label that explains the figure.
  final VoidCallback? onInfo;

  /// Screen-reader label for the ⓘ.
  final String? infoLabel;

  /// Opens what makes up the figure; a small chevron shows it's tappable.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tile = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(child: Text(label, style: context.text.bodySmall)),
            if (onInfo != null)
              Semantics(
                button: true,
                label: infoLabel,
                child: InkResponse(
                  key: Key('info-$label'),
                  radius: 16,
                  onTap: () {
                    Haptics.tap();
                    onInfo!();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Icon(
                      AppIcons.info,
                      size: 13,
                      color: context.colors.inkMuted,
                    ),
                  ),
                ),
              ),
            if (onTap != null) ...[
              const SizedBox(width: 2),
              DirectionalIcon(
                AppIcons.chevronRight,
                size: 10,
                color: context.colors.inkMuted,
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: value,
        ),
      ],
    );
    if (onTap == null) return tile;
    return InkWell(
      onTap: () {
        Haptics.tap();
        onTap!();
      },
      borderRadius: BorderRadius.circular(AppRadii.s),
      child: tile,
    );
  }
}

/// [StatTile]s side by side in equal shares, with a gap between them so
/// large amounts shrink to fit instead of running into each other.
class StatRow extends StatelessWidget {
  const StatRow({super.key, required this.children});

  final List<StatTile> children;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (i, tile) in children.indexed) ...[
        if (i > 0) const SizedBox(width: AppSpacing.l),
        Expanded(child: tile),
      ],
    ],
  );
}
