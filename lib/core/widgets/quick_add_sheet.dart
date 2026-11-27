import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../../features/appointments/add_appointment_screen.dart';
import '../../features/medicines/add_edit_medicine_screen.dart';
import '../../features/records/add_lab_report_screen.dart';
import '../../features/records/add_prescription_screen.dart';

/// Modal bottom sheet opened by the floating green (+) FAB across the app.
class QuickAddSheet extends StatelessWidget {
  const QuickAddSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.t('quick_add_title'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              l10n.t('quick_add_subtitle'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            _QuickTile(
              icon: Icons.medication_rounded,
              bg: AppColors.pillMintBg,
              fg: AppColors.primaryGreenDark,
              title: l10n.t('add_medicine'),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AddEditMedicineScreen(),
                  ),
                );
              },
            ),
            _QuickTile(
              icon: Icons.description_outlined,
              bg: AppColors.pillBlueBg,
              fg: AppColors.pillBlueText,
              title: l10n.t('add_prescription'),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AddPrescriptionScreen(),
                  ),
                );
              },
            ),
            _QuickTile(
              icon: Icons.biotech_rounded,
              bg: AppColors.pillPurpleBg,
              fg: AppColors.pillPurpleText,
              title: l10n.t('add_lab_report'),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AddLabReportScreen(),
                  ),
                );
              },
            ),
            _QuickTile(
              icon: Icons.event_available_rounded,
              bg: AppColors.pillPinkBg,
              fg: AppColors.pillPinkText,
              title: l10n.t('add_appointment'),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AddAppointmentScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final Color bg;
  final Color fg;
  final String title;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.bg,
    required this.fg,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: fg),
      ),
      title: Text(title, style: Theme.of(context).textTheme.titleSmall),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
