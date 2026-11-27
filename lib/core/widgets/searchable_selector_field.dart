import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// A clean text field that allows users to either:
/// 1) Pick from predefined suggestions (with instant search in a sleek bottom sheet), OR
/// 2) Simply type any custom name directly if their hospital/medicine isn't listed.
class SearchableSelectorField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final String? hintText;
  final IconData prefixIcon;
  final List<String> suggestions;
  final Map<String, String>? subtitles;
  final String pickerTitle;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onSuggestionSelected;

  const SearchableSelectorField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.suggestions,
    required this.pickerTitle,
    this.hintText,
    this.prefixIcon = Icons.search_rounded,
    this.subtitles,
    this.validator,
    this.onSuggestionSelected,
  });

  Future<void> _openPicker(BuildContext context) async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SuggestionPickerSheet(
        title: pickerTitle,
        suggestions: suggestions,
        subtitles: subtitles,
        initialQuery: controller.text,
      ),
    );
    if (chosen != null && chosen.trim().isNotEmpty) {
      controller.text = chosen.trim();
      onSuggestionSelected?.call(chosen.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        prefixIcon: Icon(prefixIcon, color: AppColors.primaryGreenDark, size: 20),
        suffixIcon: IconButton(
          tooltip: pickerTitle,
          onPressed: () => _openPicker(context),
          icon: const Icon(
            Icons.arrow_drop_down_circle_outlined,
            color: AppColors.primaryGreen,
          ),
        ),
      ),
    );
  }
}

class _SuggestionPickerSheet extends StatefulWidget {
  final String title;
  final List<String> suggestions;
  final Map<String, String>? subtitles;
  final String initialQuery;

  const _SuggestionPickerSheet({
    required this.title,
    required this.suggestions,
    this.subtitles,
    required this.initialQuery,
  });

  @override
  State<_SuggestionPickerSheet> createState() => _SuggestionPickerSheetState();
}

class _SuggestionPickerSheetState extends State<_SuggestionPickerSheet> {
  late final TextEditingController _filterCtrl;

  @override
  void initState() {
    super.initState();
    _filterCtrl = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _filterCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _filterCtrl.text.trim().toLowerCase();
    final filtered = widget.suggestions.where((item) {
      if (query.isEmpty) return true;
      final sub = widget.subtitles?[item]?.toLowerCase() ?? '';
      return item.toLowerCase().contains(query) || sub.contains(query);
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surfaceWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: _filterCtrl,
                      autofocus: true,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Search or type custom name...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _filterCtrl.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _filterCtrl.clear();
                                  setState(() {});
                                },
                                icon: const Icon(Icons.close_rounded, size: 18),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
              if (_filterCtrl.text.trim().isNotEmpty &&
                  !filtered.any((e) =>
                      e.toLowerCase() == _filterCtrl.text.trim().toLowerCase()))
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: 4,
                  ),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    tileColor: AppColors.pillMintBg,
                    leading: const Icon(
                      Icons.add_circle_outline_rounded,
                      color: AppColors.primaryGreenDark,
                    ),
                    title: Text(
                      'Use "${_filterCtrl.text.trim()}"',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryGreenDark,
                      ),
                    ),
                    onTap: () => Navigator.pop(context, _filterCtrl.text.trim()),
                  ),
                ),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.xs,
                    AppSpacing.lg,
                    AppSpacing.xl,
                  ),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const Divider(
                    height: 1,
                    color: AppColors.divider,
                  ),
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    final subtitle = widget.subtitles?[item];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      title: Text(
                        item,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      subtitle: subtitle != null
                          ? Text(
                              subtitle,
                              style: Theme.of(context).textTheme.bodySmall,
                            )
                          : null,
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: AppColors.textMuted,
                      ),
                      onTap: () => Navigator.pop(context, item),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
