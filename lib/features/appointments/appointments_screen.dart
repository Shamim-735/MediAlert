import 'package:flutter/material.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_formatters.dart';
import '../../core/widgets/category_badge.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/hand_drawn_pill_tab.dart';
import '../../core/widgets/mint_gradient_scaffold.dart';
import '../../state/app_controller.dart';
import 'add_appointment_screen.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  bool _showUpcoming = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = AppScope.of(context);
    final list = controller.appointments
        .where((a) => _showUpcoming ? a.isUpcoming : !a.isUpcoming)
        .toList();

    return MintGradientScaffold(
      appBar: AppBar(
        title: Text(l10n.t('appointments')),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AddAppointmentScreen()),
            ),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                HandDrawnPillTab(
                  label: l10n.t('upcoming'),
                  isSelected: _showUpcoming,
                  onTap: () => setState(() => _showUpcoming = true),
                ),
                const SizedBox(width: 8),
                HandDrawnPillTab(
                  label: l10n.t('completed'),
                  isSelected: !_showUpcoming,
                  onTap: () => setState(() => _showUpcoming = false),
                ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? EmptyStateView(
                    icon: Icons.event_available_rounded,
                    title: l10n.t('no_appointments'),
                    message: l10n.t('no_appointments_desc'),
                    actionLabel: l10n.t('add_appointment'),
                    onAction: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AddAppointmentScreen(),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final appt = list[index];
                      return GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    appt.doctorName,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                                CategoryBadge(label: appt.specialization),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${appt.clinic} • ${DateFormatters.dateTimeShort(appt.dateTime)}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            if (appt.notes != null &&
                                appt.notes!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                appt.notes!,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: () =>
                                      controller.toggleAppointmentCompleted(appt),
                                  icon: Icon(
                                    appt.isCompleted
                                        ? Icons.replay_rounded
                                        : Icons.check_circle_outline_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    appt.isCompleted
                                        ? l10n.t('upcoming')
                                        : l10n.t('mark_completed'),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      controller.deleteAppointment(appt),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: AppColors.statusMissed,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
