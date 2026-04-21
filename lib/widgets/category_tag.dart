import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';

/// Small orange tag with category name.
class CategoryTag extends StatelessWidget {
  const CategoryTag({
    super.key,
    required this.name,
    this.inverted = false,
  });

  final String name;

  /// If true, uses white background with orange text (for dark surfaces).
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: inverted ? Colors.white.withValues(alpha: 0.9) : AppColors.primary,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        name,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: inverted ? AppColors.primary : Colors.white,
        ),
      ),
    );
  }
}
