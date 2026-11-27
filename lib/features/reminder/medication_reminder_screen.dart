import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_formatters.dart';
import '../../core/widgets/medicine_icon_art.dart';
import '../../core/widgets/mint_gradient_scaffold.dart';
import '../../data/models/medicine_model.dart';
import '../../state/app_controller.dart';

/// Screen 2 – Medication Reminder matching the center screen of the attached UI reference:
/// Giant glassmorphic translucent bell with concentric sound wave arcs, bold digital clock (08:00 AM),
/// "It's time to take", medicine icon + name + dosage, large green "Mark as Taken" pill button,
/// and secondary "Take Later" action.
class MedicationReminderScreen extends StatelessWidget {
  final ScheduledDoseItem item;

  const MedicationReminderScreen({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = AppScope.of(context);
    final hm = DateFormatters.clockHoursMinutes(
      item.schedule.hour,
      item.schedule.minute,
    );
    final period = DateFormatters.clockPeriod(item.schedule.hour);
    final foodText = l10n.localizeFoodInstruction(item.medicine.foodInstruction);

    return MintGradientScaffold(
      gradient: AppColors.reminderBellGlow,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    color: AppColors.textPrimary,
                  ),
                  TextButton(
                    onPressed: () async {
                      await controller.markDoseStatus(
                        item,
                        MedicationStatus.skipped,
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.t('dose_skipped_msg'))),
                        );
                        Navigator.of(context).pop();
                      }
                    },
                    child: Text(
                      l10n.t('skip_dose'),
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
              const Spacer(flex: 2),
              // Giant translucent bell silhouette with concentric sound waves & centered clock
              SizedBox(
                width: 260,
                height: 250,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(260, 250),
                      painter: _ReminderBellPainter(),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            hm,
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge
                                ?.copyWith(
                                  fontSize: 48,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -1.4,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            period,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(flex: 2),
              Text(
                l10n.t('its_time_to_take'),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 15,
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  MedicineIconArt(
                    iconType: item.medicine.iconType,
                    size: 32,
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      item.medicine.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${item.medicine.dosage}  •  $foodText',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textMuted,
                    ),
              ),
              const Spacer(flex: 2),
              // Large pill-shaped emerald green "Mark as Taken" button
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await controller.markDoseStatus(
                      item,
                      MedicationStatus.taken,
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.t('dose_taken_msg'))),
                      );
                      Navigator.of(context).pop();
                    }
                  },
                  icon: const Icon(Icons.check_rounded, size: 22),
                  label: Text(
                    l10n.t('mark_as_taken'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    elevation: 6,
                    shadowColor: AppColors.primaryGreen.withOpacity(0.35),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              // Secondary "Take Later" action (snoozes notification for 15 mins)
              TextButton(
                onPressed: () async {
                  await controller.snoozeDose(item);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.t('snoozed_msg'))),
                    );
                    Navigator.of(context).pop();
                  }
                },
                child: Text(
                  l10n.t('take_later'),
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReminderBellPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Translucent frosted bell body
    final bellPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withOpacity(0.55),
          Colors.white.withOpacity(0.28),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final bellPath = Path()
      ..moveTo(w * 0.5, h * 0.14)
      ..cubicTo(w * 0.28, h * 0.14, w * 0.24, h * 0.34, w * 0.22, h * 0.62)
      ..quadraticBezierTo(w * 0.20, h * 0.78, w * 0.13, h * 0.84)
      ..quadraticBezierTo(w * 0.12, h * 0.88, w * 0.17, h * 0.88)
      ..lineTo(w * 0.83, h * 0.88)
      ..quadraticBezierTo(w * 0.88, h * 0.88, w * 0.87, h * 0.84)
      ..quadraticBezierTo(w * 0.80, h * 0.78, w * 0.78, h * 0.62)
      ..cubicTo(w * 0.76, h * 0.34, w * 0.72, h * 0.14, w * 0.5, h * 0.14)
      ..close();

    canvas.drawPath(bellPath, bellPaint);

    // Top bell knob
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.13),
      11,
      Paint()..color = Colors.white.withOpacity(0.6),
    );

    // Subtle concentric sound wave arcs around upper bell
    final arcPaint = Paint()
      ..color = AppColors.primaryGreen.withOpacity(0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    for (final radius in [94.0, 114.0]) {
      final rect = Rect.fromCircle(
        center: Offset(w * 0.5, h * 0.44),
        radius: radius,
      );
      canvas.drawArc(rect, -math.pi * 0.88, math.pi * 0.24, false, arcPaint);
      canvas.drawArc(rect, -math.pi * 0.36, math.pi * 0.24, false, arcPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
