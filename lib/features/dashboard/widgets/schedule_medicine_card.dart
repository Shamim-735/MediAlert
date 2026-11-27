import 'package:flutter/material.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/category_badge.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/medicine_icon_art.dart';
import '../../../data/models/medicine_model.dart';

/// Medication card matching Screen 1 reference:
/// Rounded white card, subtle icon box, bold medicine name, pastel category badge,
/// and "08:00AM • 2 pills • Before eating" with subtle taken/pending/missed status dot.
class ScheduleMedicineCard extends StatelessWidget {
  final ScheduledDoseItem item;
  final VoidCallback onTap;
  final VoidCallback? onQuickToggle;

  const ScheduleMedicineCard({
    super.key,
    required this.item,
    required this.onTap,
    this.onQuickToggle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final timeLabel = DateFormatters.time12h(
      item.schedule.hour,
      item.schedule.minute,
    );
    final foodText = l10n.localizeFoodInstruction(item.medicine.foodInstruction);
    final statusColor = switch (item.status) {
      MedicationStatus.taken => AppColors.statusTaken,
      MedicationStatus.pending => AppColors.statusPending,
      MedicationStatus.missed => AppColors.statusMissed,
      MedicationStatus.skipped => AppColors.statusSkipped,
    };

    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.iconContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: MedicineIconArt(
                  iconType: item.medicine.iconType,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.medicine.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 16.5,
                        decoration: item.status == MedicationStatus.taken
                            ? TextDecoration.lineThrough
                            : null,
                        color: item.status == MedicationStatus.taken
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                      ),
                ),
              ),
              const SizedBox(width: 8),
              CategoryBadge(label: item.medicine.category),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  '$timeLabel  •  ${item.medicine.dosage}  •  $foodText',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onQuickToggle,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item.status == MedicationStatus.taken
                            ? Icons.check_circle_rounded
                            : item.status == MedicationStatus.missed
                                ? Icons.error_outline_rounded
                                : Icons.schedule_rounded,
                        size: 13,
                        color: statusColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n.localizeStatus(item.status.name),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
