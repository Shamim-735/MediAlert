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
import '../../data/repositories/search_repository.dart';
import '../../state/app_controller.dart';

/// Screen 10 – Universal Global Search across Prescriptions, Medicines, Lab Reports,
/// Appointments, Doctors, Clinics, Dates, and Medical Notes.
class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final TextEditingController _queryCtrl = TextEditingController();
  SearchRecordType? _filterType;
  bool _newestFirst = true;
  List<UniversalSearchResult> _results = [];
  bool _loading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _runSearch();
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  Future<void> _runSearch() async {
    final controller = AppScope.of(context);
    if (controller.currentUser == null) return;
    setState(() => _loading = true);
    final res = await controller.searchAll(
      query: _queryCtrl.text,
      filterType: _filterType,
      newestFirst: _newestFirst,
    );
    if (mounted) {
      setState(() {
        _results = res;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MintGradientScaffold(
      appBar: AppBar(
        title: Text(l10n.t('global_search')),
        actions: [
          IconButton(
            tooltip: _newestFirst
                ? l10n.t('sort_newest')
                : l10n.t('sort_oldest'),
            onPressed: () {
              setState(() => _newestFirst = !_newestFirst);
              _runSearch();
            },
            icon: Icon(
              _newestFirst
                  ? Icons.arrow_downward_rounded
                  : Icons.arrow_upward_rounded,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceWhite,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: _queryCtrl,
                autofocus: true,
                onChanged: (_) => _runSearch(),
                decoration: InputDecoration(
                  hintText: l10n.t('search_all_placeholder'),
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 44,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              scrollDirection: Axis.horizontal,
              children: [
                HandDrawnPillTab(
                  label: l10n.t('all_records'),
                  isSelected: _filterType == null,
                  onTap: () {
                    setState(() => _filterType = null);
                    _runSearch();
                  },
                ),
                const SizedBox(width: 6),
                HandDrawnPillTab(
                  label: l10n.t('nav_medicines'),
                  isSelected: _filterType == SearchRecordType.medicine,
                  onTap: () {
                    setState(() => _filterType = SearchRecordType.medicine);
                    _runSearch();
                  },
                ),
                const SizedBox(width: 6),
                HandDrawnPillTab(
                  label: l10n.t('prescriptions'),
                  isSelected: _filterType == SearchRecordType.prescription,
                  onTap: () {
                    setState(() => _filterType = SearchRecordType.prescription);
                    _runSearch();
                  },
                ),
                const SizedBox(width: 6),
                HandDrawnPillTab(
                  label: l10n.t('lab_reports'),
                  isSelected: _filterType == SearchRecordType.labReport,
                  onTap: () {
                    setState(() => _filterType = SearchRecordType.labReport);
                    _runSearch();
                  },
                ),
                const SizedBox(width: 6),
                HandDrawnPillTab(
                  label: l10n.t('appointments'),
                  isSelected: _filterType == SearchRecordType.appointment,
                  onTap: () {
                    setState(() => _filterType = SearchRecordType.appointment);
                    _runSearch();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: _loading
                ? const Center(
                    child:
                        CircularProgressIndicator(color: AppColors.primaryGreen),
                  )
                : _results.isEmpty
                    ? EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: l10n.t('no_search_results'),
                        message: l10n.t('no_search_results_desc'),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        itemCount: _results.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final r = _results[index];
                          final icon = switch (r.type) {
                            SearchRecordType.medicine =>
                              Icons.medication_rounded,
                            SearchRecordType.prescription =>
                              Icons.description_outlined,
                            SearchRecordType.labReport =>
                              Icons.biotech_rounded,
                            SearchRecordType.appointment =>
                              Icons.event_available_rounded,
                          };
                          return GlassCard(
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: AppColors.pillMintBg,
                                  child: Icon(
                                    icon,
                                    color: AppColors.primaryGreenDark,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        r.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall,
                                      ),
                                      Text(
                                        r.subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                      Text(
                                        DateFormatters.fullDate(r.date),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall,
                                      ),
                                    ],
                                  ),
                                ),
                                CategoryBadge(label: r.category),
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
