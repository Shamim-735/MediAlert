import 'package:flutter/material.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/date_formatters.dart';
import '../../core/widgets/category_badge.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/hand_drawn_pill_tab.dart';
import '../../core/widgets/medicine_icon_art.dart';
import '../../core/widgets/medifolder_app_bar.dart';
import '../../state/app_controller.dart';
import 'add_lab_report_screen.dart';
import 'add_prescription_screen.dart';
import 'document_preview_screen.dart';

/// Records Tab – Medical Records Library (Prescriptions & Lab Reports) styled directly after Screen 3.
class RecordsHubScreen extends StatefulWidget {
  final VoidCallback onOpenDrawer;
  final VoidCallback onAvatarTap;

  const RecordsHubScreen({
    super.key,
    required this.onOpenDrawer,
    required this.onAvatarTap,
  });

  @override
  State<RecordsHubScreen> createState() => _RecordsHubScreenState();
}

class _RecordsHubScreenState extends State<RecordsHubScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _activeFilter = 'all'; // 'all', 'prescriptions', 'labs'

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = AppScope.of(context);
    final q = _searchCtrl.text.trim().toLowerCase();

    final prescriptions = controller.prescriptions.where((p) {
      if (q.isEmpty) return true;
      return p.title.toLowerCase().contains(q) ||
          p.doctorName.toLowerCase().contains(q) ||
          p.hospitalClinic.toLowerCase().contains(q) ||
          p.diagnosis.toLowerCase().contains(q);
    }).toList();

    final labs = controller.labReports.where((r) {
      if (q.isEmpty) return true;
      return r.title.toLowerCase().contains(q) ||
          r.labName.toLowerCase().contains(q) ||
          r.testCategory.toLowerCase().contains(q) ||
          (r.summaryResult?.toLowerCase().contains(q) ?? false);
    }).toList();

    final items = <_RecordCardEntry>[];
    if (_activeFilter == 'all' || _activeFilter == 'prescriptions') {
      for (final p in prescriptions) {
        items.add(
          _RecordCardEntry(
            title: p.title,
            category: p.category,
            subtitle: '${p.doctorName} • ${DateFormatters.fullDate(p.date)}',
            iconType: 'document',
            hasFile: p.encryptedFilePath != null,
            onTap: () => _showRecordActions(
              context,
              title: p.title,
              details:
                  '${p.doctorName}\n${p.hospitalClinic}\n${p.diagnosis}\n${DateFormatters.fullDate(p.date)}\n\n${p.notes ?? ''}',
              encryptedPath: p.encryptedFilePath,
              fileType: p.fileType,
              onEdit: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AddPrescriptionScreen(existing: p),
                ),
              ),
              onDelete: () => controller.deletePrescription(p),
            ),
          ),
        );
      }
    }
    if (_activeFilter == 'all' || _activeFilter == 'labs') {
      for (final r in labs) {
        items.add(
          _RecordCardEntry(
            title: r.title,
            category: r.testCategory,
            subtitle: '${r.labName} • ${DateFormatters.fullDate(r.testDate)}',
            iconType: 'lab',
            hasFile: r.encryptedFilePath != null,
            onTap: () => _showRecordActions(
              context,
              title: r.title,
              details:
                  '${r.labName} (${r.testCategory})\n${DateFormatters.fullDate(r.testDate)}\n${r.summaryResult ?? ''}\n\n${r.notes ?? ''}',
              encryptedPath: r.encryptedFilePath,
              fileType: r.fileType,
              onEdit: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AddLabReportScreen(existing: r),
                ),
              ),
              onDelete: () => controller.deleteLabReport(r),
            ),
          ),
        );
      }
    }

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          MediFolderAppBar(
            userName: controller.currentUser?.fullName ?? 'Margaret',
            onMenuTap: widget.onOpenDrawer,
            onAvatarTap: widget.onAvatarTap,
          ),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceWhite,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: l10n.t('search_hint'),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textMuted,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 44,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              scrollDirection: Axis.horizontal,
              children: [
                HandDrawnPillTab(
                  label: l10n.t('all_records'),
                  isSelected: _activeFilter == 'all',
                  onTap: () => setState(() => _activeFilter = 'all'),
                ),
                const SizedBox(width: 8),
                HandDrawnPillTab(
                  label: l10n.t('prescriptions'),
                  isSelected: _activeFilter == 'prescriptions',
                  onTap: () => setState(() => _activeFilter = 'prescriptions'),
                ),
                const SizedBox(width: 8),
                HandDrawnPillTab(
                  label: l10n.t('lab_reports'),
                  isSelected: _activeFilter == 'labs',
                  onTap: () => setState(() => _activeFilter = 'labs'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: items.isEmpty
                ? EmptyStateView(
                    icon: Icons.folder_copy_outlined,
                    title: _activeFilter == 'labs'
                        ? l10n.t('no_lab_reports')
                        : l10n.t('no_prescriptions'),
                    message: _activeFilter == 'labs'
                        ? l10n.t('no_lab_reports_desc')
                        : l10n.t('no_prescriptions_desc'),
                    actionLabel: _activeFilter == 'labs'
                        ? l10n.t('add_lab_report')
                        : l10n.t('add_prescription'),
                    onAction: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => _activeFilter == 'labs'
                            ? const AddLabReportScreen()
                            : const AddPrescriptionScreen(),
                      ),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      0,
                      AppSpacing.lg,
                      120,
                    ),
                    itemCount: items.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.78,
                    ),
                    itemBuilder: (context, index) {
                      final entry = items[index];
                      return GlassCard(
                        onTap: entry.onTap,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: CategoryBadge(label: entry.category),
                                ),
                                if (entry.hasFile)
                                  const Icon(
                                    Icons.lock_outline_rounded,
                                    size: 15,
                                    color: AppColors.primaryGreenDark,
                                  ),
                              ],
                            ),
                            Expanded(
                              child: Center(
                                child: MedicineIconArt(
                                  iconType: entry.iconType,
                                  size: 56,
                                ),
                              ),
                            ),
                            Text(
                              entry.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              entry.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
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

  void _showRecordActions(
    BuildContext context, {
    required String title,
    required String details,
    required String? encryptedPath,
    required String? fileType,
    required VoidCallback onEdit,
    required Future<void> Function() onDelete,
  }) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(details, style: Theme.of(ctx).textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.lg),
            if (encryptedPath != null && fileType != null) ...[
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => DocumentPreviewScreen(
                        title: title,
                        encryptedPath: encryptedPath,
                        fileType: fileType,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.visibility_outlined),
                label: Text(l10n.t('preview_document')),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      onEdit();
                    },
                    child: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.statusMissed,
                      side: const BorderSide(color: AppColors.statusMissed),
                    ),
                    onPressed: () async {
                      Navigator.pop(ctx);
                      await onDelete();
                    },
                    child: Text(l10n.t('delete')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RecordCardEntry {
  final String title;
  final String category;
  final String subtitle;
  final String iconType;
  final bool hasFile;
  final VoidCallback onTap;

  const _RecordCardEntry({
    required this.title,
    required this.category,
    required this.subtitle,
    required this.iconType,
    required this.hasFile,
    required this.onTap,
  });
}
