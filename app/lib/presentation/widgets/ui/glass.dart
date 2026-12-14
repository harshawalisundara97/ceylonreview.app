import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';

/// Frosted surface. **Expensive** — `BackdropFilter` re-samples everything
/// behind it each frame — so use only on fixed overlays (nav bar, map
/// controls, hero buttons, sheets), never inside a scrolling list. Inside
/// lists use [GlassPanel.solid], which looks close without the blur.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(AppRadius.lg)),
    this.blur = 20,
    this.tint,
    this.padding,
  }) : solidFallback = false;

  /// Same look, no blur — safe inside scrolling content.
  const GlassPanel.solid({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(AppRadius.lg)),
    this.tint,
    this.padding,
  })  : blur = 0,
        solidFallback = true;

  final Widget child;
  final BorderRadius borderRadius;
  final double blur;
  final Color? tint;
  final EdgeInsetsGeometry? padding;
  final bool solidFallback;

  @override
  Widget build(BuildContext context) {
    final fill = tint ??
        AppColors.surface.withValues(alpha: solidFallback ? 0.92 : 0.62);
    final box = DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: borderRadius,
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: padding == null ? child : Padding(padding: padding!, child: child),
    );
    if (solidFallback || blur == 0) {
      return ClipRRect(borderRadius: borderRadius, child: box);
    }
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: box,
      ),
    );
  }
}

/// 44px circular glass button for use over photography (back, save, share).
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.iconColor,
    this.size = AppSpacing.minTap,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final Color? iconColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: SizedBox.square(
        dimension: size,
        child: GlassPanel(
          borderRadius: BorderRadius.circular(size),
          tint: context.tokens.bgDeep.withValues(alpha: 0.45),
          blur: 12,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: Center(
                child: Icon(icon,
                    size: 20, color: iconColor ?? AppColors.textPrimary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
