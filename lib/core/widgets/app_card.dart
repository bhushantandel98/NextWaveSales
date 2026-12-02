import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Crisp 1px-bordered white surface card used across Employee and Admin flows.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
    this.color,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      side: BorderSide(
        color: borderColor ?? cs.outlineVariant,
        width: 1,
      ),
    );

    return Material(
      color: color ?? cs.surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : InkWell(
              onTap: onTap,
              child: Padding(padding: padding, child: child),
            ),
    );
  }
}

enum StatusTone { success, warning, error, neutral }

class StatusPill extends StatelessWidget {
  final String label;
  final StatusTone tone;
  final IconData? icon;

  const StatusPill({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final (bg, fg) = switch (tone) {
      StatusTone.success => isDark
          ? (const Color(0xFF0F4C2B), const Color(0xFFA7F3D0))
          : (AppColors.successContainer, AppColors.onSuccessContainer),
      StatusTone.warning => isDark
          ? (const Color(0xFF451A03), const Color(0xFFFDE68A))
          : (AppColors.warningContainer, AppColors.onWarningContainer),
      StatusTone.error => isDark
          ? (const Color(0xFF450A0A), const Color(0xFFFECACA))
          : (AppColors.errorContainer, AppColors.onErrorContainer),
      StatusTone.neutral => (cs.surfaceContainer, cs.onSurfaceVariant),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
