import 'package:flutter/material.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_formatters.dart';
import '../../core/widgets/category_badge.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/medicine_icon_art.dart';
import '../../core/widgets/mint_gradient_scaffold.dart';
import '../../data/models/medicine_model.dart';
import '../../state/app_controller.dart';
import '../reminder/medication_reminder_screen.dart';
import 'add_edit_medicine_screen.dart';

class MedicineDetailScreen extends StatefulWidget {
  final MedicineModel medicine;

  const MedicineDetailScreen({super.key, required this.medicine});

  @override
  State<MedicineDetailScreen> createState() => _MedicineDetailScreenState();
}

class _MedicineDetailScreenState extends State<MedicineDetailScreen> {
  List<MedicationScheduleModel> _schedules = [];
  List<MedicationLogModel> _history = [];
  bool _loading = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  Future<void> _load() async {
    final controller = AppScope.of(context);
    final schedules =
        await controller.getSchedulesForMedicine(widget.medicine.id);
    final history = await controller.getHistoryForMedicine(widget.medicine.id);
    if (mounted) {
      setState(() {
        _schedules = schedules;
        _history = history;
        _loading = false;
      });
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.t('confirm_delete')),
        content: Text(l10n.t('confirm_delete_msg')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              l10n.t('delete'),
              style: const TextStyle(color: AppColors.statusMissed),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await AppScope.of(context).deleteMedicine(widget.medicine.id);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final med = widget.medicine;

    return MintGradientScaffold(
      appBar: AppBar(
        title: Text(l10n.t('medicine_details')),
        actions: [
          IconButton(
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AddEditMedicineScreen(
                    existingMedicine: med,
                    existingSchedules: _schedules,
                  ),
                ),
              );
              if (mounted) _load();
            },
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline_rounded),
            color: AppColors.statusMissed,
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primaryGreen),
            )
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                GlassCard(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    children: [
                      MedicineIconArt(iconType: med.iconType, size: 72),
                      const SizedBox(height: AppSpacing.md),
                      CategoryBadge(label: med.category),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        med.name,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      if (med.description.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          med.description,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: [
                          _InfoChip(label: l10n.t('dosage'), value: med.dosage),
                          const SizedBox(width: 8),
                          _InfoChip(
                            label: l10n.t('frequency'),
                            value: med.frequency,
                          ),
                          const SizedBox(width: 8),
                          _InfoChip(
                            label: l10n.t('duration_days'),
                            value: '${med.durationDays}d',
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.restaurant_rounded,
                            size: 16,
                            color: AppColors.primaryGreenDark,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            l10n.localizeFoodInstruction(med.foodInstruction),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (_schedules.isNotEmpty) ...[
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.t('reminder_times'),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _schedules.map((s) {
                            return ActionChip(
                              backgroundColor: AppColors.pillMintBg,
                              side: BorderSide.none,
                              avatar: const Icon(
                                Icons.alarm_rounded,
                                size: 16,
                                color: AppColors.primaryGreenDark,
                              ),
                              label: Text(
                                DateFormatters.time12h(s.hour, s.minute),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryGreenDark,
                                ),
                              ),
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => MedicationReminderScreen(
                                    item: ScheduledDoseItem(
                                      medicine: med,
                                      schedule: s,
                                      status: MedicationStatus.pending,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.t('medication_history'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (_history.isEmpty)
                        Text(
                          'No logged doses yet.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        )
                      else
                        ..._history.take(12).map((log) {
                          final color = switch (log.status) {
                            MedicationStatus.taken => AppColors.statusTaken,
                            MedicationStatus.pending => AppColors.statusPending,
                            MedicationStatus.missed => AppColors.statusMissed,
                            MedicationStatus.skipped => AppColors.statusSkipped,
                          };
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: color.withOpacity(0.15),
                              child: Icon(
                                log.status == MedicationStatus.taken
                                    ? Icons.check_rounded
                                    : Icons.schedule_rounded,
                                size: 16,
                                color: color,
                              ),
                            ),
                            title: Text(log.scheduledDate),
                            trailing: Text(
                              l10n.localizeStatus(log.status.name),
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: color,
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;

  const _InfoChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.mintSoft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ],
        ),
      ),
    );
  }
}
