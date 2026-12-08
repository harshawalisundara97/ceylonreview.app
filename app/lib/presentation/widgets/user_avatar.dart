import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// Initials avatar: accent-bright disc with a thin gradient ring
/// (accent → active category) that separates it from photography.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, this.radius = 20});

  final String name;
  final double radius;

  static String initialsOf(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    final initials = parts
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p.characters.first.toUpperCase())
        .join();
    return initials.isEmpty ? '?' : initials;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final ring = radius >= 28 ? 3.0 : 2.0;

    return Semantics(
      label: name,
      image: true,
      child: Container(
        width: radius * 2,
        height: radius * 2,
        padding: EdgeInsets.all(ring),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: SweepGradient(colors: [
            tokens.accentBright,
            tokens.categoryColor,
            tokens.accent,
            tokens.accentBright,
          ]),
        ),
        child: Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.bg,
          ),
          padding: EdgeInsets.all(ring * 0.75),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tokens.accentBright,
            ),
            child: ExcludeSemantics(
              child: Text(
                initialsOf(name),
                style: TextStyle(
                  color: AppColors.bg,
                  fontWeight: FontWeight.w700,
                  fontSize: radius * 0.66,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
