import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CategoryStyle {
  final Color background;
  final Color foreground;
  final IconData icon;

  const CategoryStyle({
    required this.background,
    required this.foreground,
    required this.icon,
  });
}

class CategoryStyles {
  CategoryStyles._();

  static CategoryStyle forCategory(String category) {
    final normalized = category.trim().toLowerCase();
    return switch (normalized) {
      'antibiotic' || 'antibiotics' || 'cardiology' || 'blood test' => const CategoryStyle(
          background: AppColors.pillPinkBg,
          foreground: AppColors.pillPinkText,
          icon: Icons.medication_rounded,
        ),
      'antihistamine' || 'antihistamines' || 'imaging' || 'allergy' || 'dermatology' => const CategoryStyle(
          background: AppColors.pillPurpleBg,
          foreground: AppColors.pillPurpleText,
          icon: Icons.vaccines_rounded,
        ),
      'nsaid' || 'pain relief' || 'biochemistry' || 'prescription' || 'general' || 'general medicine' => const CategoryStyle(
          background: AppColors.pillBlueBg,
          foreground: AppColors.pillBlueText,
          icon: Icons.medical_services_rounded,
        ),
      'ace' || 'cardiovascular' || 'radiology' || 'other' => const CategoryStyle(
          background: AppColors.pillGrayBg,
          foreground: AppColors.pillGrayText,
          icon: Icons.favorite_outline_rounded,
        ),
      'vitamin' || 'supplement' || 'wellness' || 'hematology' => const CategoryStyle(
          background: AppColors.pillMintBg,
          foreground: AppColors.pillMintText,
          icon: Icons.eco_rounded,
        ),
      'gastric' || 'antacid' || 'diabetes' || 'endocrinology & diabetes' => const CategoryStyle(
          background: AppColors.pillAmberBg,
          foreground: AppColors.pillAmberText,
          icon: Icons.health_and_safety_rounded,
        ),
      _ => const CategoryStyle(
          background: AppColors.pillAmberBg,
          foreground: AppColors.pillAmberText,
          icon: Icons.folder_copy_rounded,
        ),
    };
  }
}
