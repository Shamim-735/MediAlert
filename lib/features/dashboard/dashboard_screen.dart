import 'package:flutter/material.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_formatters.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/hand_drawn_underline.dart';
import '../../core/widgets/medifolder_app_bar.dart';
import '../../data/models/medicine_model.dart';
import '../../state/app_controller.dart';
import '../medicines/add_edit_medicine_screen.dart';
import '../reminder/medication_reminder_screen.dart';
import '../search/global_search_screen.dart';
import 'widgets/schedule_medicine_card.dart';
import 'widgets/week_month_calendar.dart';

/// Screen 1 – Medical Dashboard matching the attached UI reference.
class DashboardScreen extends StatelessWidget {
  final VoidCallback onOpenDrawer;
  final ValueChanged<int> onSwitchTab;

  const DashboardScreen({
    super.key,
    required this.onOpenDrawer,
    required this.onSwitchTab,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = AppScope.of(context);
    final user = controller.currentUser;
    final doses = controller.scheduledDoses;
    final isToday = DateFormatters.isSameDay(
      controller.selectedDate,
      DateTime.now(),
    );

    final upcomingAppointments =
        controller.appointments.where((a) => a.isUpcoming).toList();

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primaryGreen,
        onRefresh: controller.refreshAllData,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: MediFolderAppBar(
                userName: user?.fullName ?? 'Margaret',
                onMenuTap: onOpenDrawer,
                onAvatarTap: () => onSwitchTab(4),
                onSearchTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const GlobalSearchScreen()),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
            SliverToBoxAdapter(
              child: WeekMonthCalendar(
                selectedDate: controller.selectedDate,
                completionMap: controller.weekCompletion,
                onDateSelected: controller.selectDate,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: HandDrawnUnderline(
                    child: Text(
                      isToday
                          ? l10n.t('today_should_take')
                          : l10n.t('schedule_for_day'),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontSize: 22.5,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
            if (doses.isEmpty)
              SliverToBoxAdapter(
                child: EmptyStateView(
                  icon: Icons.medication_liquid_rounded,
                  title: l10n.t('no_meds_today'),
                  message: l10n.t('no_meds_today_desc'),
                  actionLabel: l10n.t('add_medicine'),
                  onAction: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AddEditMedicineScreen(),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                sliver: SliverList.separated(
                  itemCount: doses.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final item = doses[index];
                    return ScheduleMedicineCard(
                      item: item,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => MedicationReminderScreen(item: item),
                        ),
                      ),
                      onQuickToggle: () {
                        final nextStatus =
                            item.status == MedicationStatus.taken
                                ? MedicationStatus.pending
                                : MedicationStatus.taken;
                        controller.markDoseStatus(item, nextStatus);
                      },
                    );
                  },
                ),
              ),
            if (upcomingAppointments.isNotEmpty) ...[
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: GlassCard(
                    onTap: () => onSwitchTab(1),
                    color: AppColors.mintSoft,
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.primaryGreen.withOpacity(0.16),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.event_available_rounded,
                            color: AppColors.primaryGreenDark,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.t('upcoming_appointment'),
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                upcomingAppointments.first.doctorName,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                '${DateFormatters.dateTimeShort(upcomingAppointments.first.dateTime)} • ${upcomingAppointments.first.clinic}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            // Bottom padding to clear floating green (+) FAB and nav bar
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        ),
      ),
    );
  }
}
