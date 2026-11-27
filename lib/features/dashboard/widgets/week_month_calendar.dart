import 'package:flutter/material.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/date_formatters.dart';

/// Exact Screen 1 calendar header:
/// Month/Year on left, "Week • Month" green toggle on right,
/// and 7-day circle strip with checkmarks on completed days, active dot, and lock icons on future days.
class WeekMonthCalendar extends StatefulWidget {
  final DateTime selectedDate;
  final Map<String, bool> completionMap;
  final ValueChanged<DateTime> onDateSelected;

  const WeekMonthCalendar({
    super.key,
    required this.selectedDate,
    required this.completionMap,
    required this.onDateSelected,
  });

  @override
  State<WeekMonthCalendar> createState() => _WeekMonthCalendarState();
}

class _WeekMonthCalendarState extends State<WeekMonthCalendar> {
  bool _isMonthView = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final startOfWeek = widget.selectedDate
        .subtract(Duration(days: widget.selectedDate.weekday % 7));
    final weekDays =
        List.generate(7, (i) => startOfWeek.add(Duration(days: i)));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormatters.monthYear(widget.selectedDate),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
              ),
              Row(
                children: [
                  _ViewModeButton(
                    label: l10n.t('week'),
                    active: !_isMonthView,
                    onTap: () => setState(() => _isMonthView = false),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      '•',
                      style: TextStyle(
                        color: AppColors.primaryGreen,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  _ViewModeButton(
                    label: l10n.t('month'),
                    active: _isMonthView,
                    onTap: () => setState(() => _isMonthView = true),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (!_isMonthView)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: weekDays.map((day) {
                final key = DateFormatters.isoDate(day);
                final isSelected =
                    DateFormatters.isSameDay(day, widget.selectedDate);
                final isToday = DateFormatters.isSameDay(day, todayOnly);
                final isFuture = day.isAfter(todayOnly);
                final isCompleted = widget.completionMap[key] ?? false;

                return Expanded(
                  child: GestureDetector(
                    onTap: () => widget.onDateSelected(day),
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isFuture
                                ? Colors.white.withOpacity(0.45)
                                : AppColors.surfaceWhite,
                            border: isSelected
                                ? Border.all(
                                    color: AppColors.primaryGreen,
                                    width: 1.8,
                                  )
                                : null,
                            boxShadow: isFuture
                                ? null
                                : [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                          ),
                          alignment: Alignment.center,
                          child: _buildDayIcon(
                            isToday: isToday,
                            isFuture: isFuture,
                            isCompleted: isCompleted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          DateFormatters.shortDayName(day),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DateFormatters.dayNumber(day),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? AppColors.textPrimary
                                : AppColors.textPrimary.withOpacity(0.82),
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: isSelected ? 5 : 0,
                          height: isSelected ? 5 : 0,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryGreen,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          )
        else
          _MonthGrid(
            selectedDate: widget.selectedDate,
            onDateSelected: (d) {
              widget.onDateSelected(d);
              setState(() => _isMonthView = false);
            },
          ),
      ],
    );
  }

  Widget _buildDayIcon({
    required bool isToday,
    required bool isFuture,
    required bool isCompleted,
  }) {
    if (isFuture) {
      return Icon(
        Icons.lock_outline_rounded,
        size: 16,
        color: AppColors.textSecondary.withOpacity(0.65),
      );
    }
    if (isCompleted) {
      return const Icon(
        Icons.check_rounded,
        size: 18,
        color: AppColors.primaryGreen,
      );
    }
    if (isToday) {
      return const Text('😊', style: TextStyle(fontSize: 16));
    }
    return Icon(
      Icons.schedule_rounded,
      size: 16,
      color: AppColors.statusPending.withOpacity(0.85),
    );
  }
}

class _ViewModeButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ViewModeButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active
                  ? AppColors.primaryGreenDark
                  : AppColors.primaryGreen.withOpacity(0.75),
            ),
          ),
          const SizedBox(height: 2),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: active ? 28 : 0,
            height: 2,
            decoration: BoxDecoration(
              color: AppColors.primaryGreen,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  const _MonthGrid({
    required this.selectedDate,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    final firstOfMonth = DateTime(selectedDate.year, selectedDate.month, 1);
    final daysInMonth =
        DateTime(selectedDate.year, selectedDate.month + 1, 0).day;
    final leadingEmpty = firstOfMonth.weekday % 7;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withOpacity(0.95),
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: leadingEmpty + daysInMonth,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 7,
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
        ),
        itemBuilder: (context, index) {
          if (index < leadingEmpty) return const SizedBox.shrink();
          final dayNum = index - leadingEmpty + 1;
          final date = DateTime(selectedDate.year, selectedDate.month, dayNum);
          final isSelected = DateFormatters.isSameDay(date, selectedDate);
          return GestureDetector(
            onTap: () => onDateSelected(date),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.primaryGreen : Colors.transparent,
              ),
              child: Text(
                '$dayNum',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
