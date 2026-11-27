import 'package:flutter/material.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_formatters.dart';
import '../../core/widgets/category_badge.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/medifolder_app_bar.dart';
import '../../data/models/medicine_model.dart';
import '../../state/app_controller.dart';
import '../appointments/add_appointment_screen.dart';
import '../appointments/appointments_screen.dart';
import '../dashboard/widgets/schedule_medicine_card.dart';
import '../dashboard/widgets/week_month_calendar.dart';
import '../reminder/medication_reminder_screen.dart';

/// Calendar Tab – Combined medication schedules & doctor appointments timeline.
class CalendarScheduleScreen extends StatelessWidget {
  final VoidCallback onOpenDrawer;
  final VoidCallback onAvatarTap;

  const CalendarScheduleScreen({
    super.key,
    required this.onOpenDrawer,
    required this.onAvatarTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = AppScope.of(context);
    final selected = controller.selectedDate;
    final dayAppointments = controller.appointments
        .where((a) => DateFormatters.isSameDay(a.dateTime, selected))
        .toList();

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: MediFolderAppBar(
              userName: controller.currentUser?.fullName ?? 'Margaret',
              onMenuTap: onOpenDrawer,
              onAvatarTap: onAvatarTap,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
          SliverToBoxAdapter(
            child: WeekMonthCalendar(
              selectedDate: selected,
              completionMap: controller.weekCompletion,
              onDateSelected: controller.selectDate,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.t('appointments'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AppointmentsScreen(),
                      ),
                    ),
                    child: Text(l10n.t('all_records')),
                  ),
                ],
              ),
            ),
          ),
          if (dayAppointments.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: GlassCard(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AddAppointmentScreen(),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.event_note_rounded,
                        color: AppColors.primaryGreen,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.t('no_appointments'),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      const Icon(Icons.add_circle_outline_rounded,
                          color: AppColors.primaryGreen),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              sliver: SliverList.separated(
                itemCount: dayAppointments.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final appt = dayAppointments[index];
                  return GlassCard(
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.pillBlueBg,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.local_hospital_rounded,
                            color: AppColors.pillBlueText,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                appt.doctorName,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                '${appt.clinic} • ${DateFormatters.time12h(appt.dateTime.hour, appt.dateTime.minute)}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        CategoryBadge(label: appt.specialization),
                      ],
                    ),
                  );
                },
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Text(
                l10n.t('nav_medicines'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
          if (controller.scheduledDoses.isEmpty)
            SliverToBoxAdapter(
              child: EmptyStateView(
                icon: Icons.calendar_today_rounded,
                title: l10n.t('no_meds_today'),
                message: l10n.t('no_meds_today_desc'),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              sliver: SliverList.separated(
                itemCount: controller.scheduledDoses.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = controller.scheduledDoses[index];
                  return ScheduleMedicineCard(
                    item: item,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => MedicationReminderScreen(item: item),
                      ),
                    ),
                    onQuickToggle: () => controller.markDoseStatus(
                      item,
                      item.status == MedicationStatus.taken
                          ? MedicationStatus.pending
                          : MedicationStatus.taken,
                    ),
                  );
                },
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }
}
