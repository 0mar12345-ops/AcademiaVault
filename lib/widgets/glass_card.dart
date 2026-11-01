import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Wraps [child] with a pointer cursor on hover.
///
/// The app wraps everything in a root-level `SelectionArea` (see main.dart)
/// so that body text is selectable. A side effect: every [Text] widget
/// claims the mouse cursor for itself (defaulting to the text/I-beam
/// cursor) via its own internal `MouseRegion`, which sits deeper in the
/// tree than — and therefore wins over — any cursor set by an ancestor
/// `MouseRegion` alone. Matching [InkWell]'s own approach, this also
/// publishes the click cursor through [DefaultSelectionStyle] so
/// descendant [Text] widgets pick it up instead of falling back to the
/// text cursor.
class ClickableCursor extends StatelessWidget {
  final Widget child;
  const ClickableCursor({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: DefaultSelectionStyle.merge(
        mouseCursor: SystemMouseCursors.click,
        child: child,
      ),
    );
  }
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;
  final Color? backgroundColor;
  final double borderRadius;
  final VoidCallback? onTap;
  final List<BoxShadow>? shadows;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.borderColor,
    this.backgroundColor,
    this.borderRadius = 16,
    this.onTap,
    this.shadows,
  });

  @override
  Widget build(BuildContext context) {
    final card = GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: borderColor ?? AppColors.border, width: 1),
          boxShadow: shadows,
        ),
        padding: padding ?? const EdgeInsets.all(16),
        child: child,
      ),
    );
    return onTap == null ? card : ClickableCursor(child: card);
  }
}

class GlowCard extends StatelessWidget {
  final Widget child;
  final Color glowColor;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final VoidCallback? onTap;

  const GlowCard({
    super.key,
    required this.child,
    required this.glowColor,
    this.padding,
    this.borderRadius = 16,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: glowColor.withAlpha(70), width: 1),
          boxShadow: [
            BoxShadow(
              color: glowColor.withAlpha(10),
              blurRadius: 10,
              spreadRadius: 0,
            ),
          ],
        ),
        padding: padding ?? const EdgeInsets.all(16),
        child: child,
      ),
    );
    return onTap == null ? card : ClickableCursor(child: card);
  }
}

/// A lighter-weight alternative to [GlassCard] for content that shouldn't
/// read as "boxed" — a single top divider stands in for a full border.
class DividerBlock extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? dividerColor;

  const DividerBlock({
    super.key,
    required this.child,
    this.padding,
    this.dividerColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 1, color: dividerColor ?? AppColors.border),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: Text(action!, style: const TextStyle(fontSize: 13)),
            ),
        ],
      ),
    );
  }
}

class CategoryBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const CategoryBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
