import 'package:flutter/material.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/category_badge.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/hand_drawn_pill_tab.dart';
import '../../core/widgets/medicine_icon_art.dart';
import '../../core/widgets/medifolder_app_bar.dart';
import '../../state/app_controller.dart';
import 'add_edit_medicine_screen.dart';
import 'medicine_detail_screen.dart';

/// Screen 3 – Medicines Library matching the right-hand screen of the attached UI reference:
/// Search bar, horizontally scrollable category filters with hand-drawn oval active pill,
/// and 2-column grid of rounded white cards with pastel category badge & medicine artwork.
class MedicinesLibraryScreen extends StatefulWidget {
  final VoidCallback onOpenDrawer;
  final VoidCallback onAvatarTap;

  const MedicinesLibraryScreen({
    super.key,
    required this.onOpenDrawer,
    required this.onAvatarTap,
  });

  @override
  State<MedicinesLibraryScreen> createState() => _MedicinesLibraryScreenState();
}

class _MedicinesLibraryScreenState extends State<MedicinesLibraryScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = AppScope.of(context);
    final query = _searchCtrl.text.trim().toLowerCase();

    final categories = [
      ('All', l10n.t('all_medicines')),
      ('Antibiotic', l10n.t('antibiotics')),
      ('Antihistamine', l10n.t('antihistamines')),
      ('NSAID', l10n.t('nsaid')),
      ('Gastric', l10n.t('gastric')),
      ('ACE', l10n.t('ace')),
      ('Diabetes', l10n.t('diabetes')),
      ('Vitamin', l10n.t('vitamins')),
    ];

    final filtered = controller.medicines.where((m) {
      final matchCat = _selectedCategory == 'All' ||
          m.category.toLowerCase() == _selectedCategory.toLowerCase();
      final matchQuery = query.isEmpty ||
          m.name.toLowerCase().contains(query) ||
          m.category.toLowerCase().contains(query) ||
          m.description.toLowerCase().contains(query);
      return matchCat && matchQuery;
    }).toList();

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
                  hintText: l10n.t('search'),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textMuted,
                  ),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                        )
                      : null,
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
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final (value, label) = categories[index];
                return HandDrawnPillTab(
                  label: label,
                  isSelected: _selectedCategory == value,
                  onTap: () => setState(() => _selectedCategory = value),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: filtered.isEmpty
                ? EmptyStateView(
                    icon: Icons.medication_outlined,
                    title: l10n.t('no_meds_today'),
                    message: l10n.t('no_meds_today_desc'),
                    actionLabel: l10n.t('add_medicine'),
                    onAction: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AddEditMedicineScreen(),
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
                    itemCount: filtered.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.78,
                    ),
                    itemBuilder: (context, index) {
                      final med = filtered[index];
                      return GlassCard(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MedicineDetailScreen(medicine: med),
                          ),
                        ),
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CategoryBadge(label: med.category),
                            Expanded(
                              child: Center(
                                child: MedicineIconArt(
                                  iconType: med.iconType,
                                  size: 56,
                                ),
                              ),
                            ),
                            Text(
                              med.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              med.description.isNotEmpty
                                  ? med.description
                                  : '${med.dosage} • ${l10n.localizeFoodInstruction(med.foodInstruction)}',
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
}
