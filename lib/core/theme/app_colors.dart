import 'package:flutter/material.dart';

/// Centralized color palette matching the MediFolder mint-green UI design language.
class AppColors {
  AppColors._();

  // Primary Brand Greens
  static const Color primaryGreen = Color(0xFF2CC56F);
  static const Color primaryGreenDark = Color(0xFF1EA358);
  static const Color primaryGreenLight = Color(0xFF56DA8E);

  // Soft Mint & Pastel Gradients
  static const Color mintTop = Color(0xFFD6F5E3);
  static const Color mintMid = Color(0xFFE9FBF0);
  static const Color mintSoft = Color(0xFFF3FDF7);
  static const Color navBarMint = Color(0xFFEAF8EE);
  static const Color bellGlow = Color(0xFFC5F0D6);

  // Neutrals & Surfaces
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color iconContainer = Color(0xFFF6F8F7);
  static const Color divider = Color(0xFFE9EFEC);
  static const Color borderSubtle = Color(0xFFE1ECE5);

  // Typography Neutrals
  static const Color textPrimary = Color(0xFF141A17);
  static const Color textSecondary = Color(0xFF6B7771);
  static const Color textMuted = Color(0xFF9AA6A0);

  // Pastel Category Pills (Soft Pink, Purple, Blue, Neutral, Mint, Amber)
  static const Color pillPinkBg = Color(0xFFFDE2EC);
  static const Color pillPinkText = Color(0xFFC94A78);

  static const Color pillPurpleBg = Color(0xFFEDE2FD);
  static const Color pillPurpleText = Color(0xFF7B4EC2);

  static const Color pillBlueBg = Color(0xFFDFF0FE);
  static const Color pillBlueText = Color(0xFF3982C6);

  static const Color pillGrayBg = Color(0xFFECEFF1);
  static const Color pillGrayText = Color(0xFF5B6B73);

  static const Color pillMintBg = Color(0xFFDFF7EA);
  static const Color pillMintText = Color(0xFF1F9A54);

  static const Color pillAmberBg = Color(0xFFFFF1D6);
  static const Color pillAmberText = Color(0xFFB87414);

  // Semantic Status Colors
  static const Color statusTaken = Color(0xFF2CC56F);
  static const Color statusPending = Color(0xFFF2A93B);
  static const Color statusMissed = Color(0xFFE55966);
  static const Color statusSkipped = Color(0xFF8B9992);

  // Signature Screen Gradient (Mint top fading seamlessly into clean white)
  static const LinearGradient screenMintGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0.0, 0.36, 0.72, 1.0],
    colors: [
      mintTop,
      mintMid,
      mintSoft,
      surfaceWhite,
    ],
  );

  // Reminder Screen Radial Mint Glow
  static const RadialGradient reminderBellGlow = RadialGradient(
    center: Alignment(0.0, -0.35),
    radius: 0.95,
    colors: [
      Color(0xFFC9F2D9),
      Color(0xFFE8FAEF),
      Color(0xFFFFFFFF),
    ],
    stops: [0.0, 0.55, 1.0],
  );
}
