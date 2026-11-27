import 'package:flutter/material.dart';
import '../theme/app_spacing.dart';
import '../utils/category_styles.dart';

/// Pastel category pill badge matching NSAID (blue), Antihistamine (purple), Antibiotic (pink), ACE (gray).
class CategoryBadge extends StatelessWidget {
  final String label;
  final Color? backgroundColor;
  final Color? textColor;
  final double fontSize;

  const CategoryBadge({
    super.key,
    required this.label,
    this.backgroundColor,
    this.textColor,
    this.fontSize = 11.5,
  });

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyles.forCategory(label);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor ?? style.background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: textColor ?? style.foreground,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
      ),
    );
  }
}
