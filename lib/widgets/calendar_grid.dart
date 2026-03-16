import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';
import '../theme/app_theme.dart';
import 'day_cell.dart';

class CalendarGrid extends ConsumerWidget {
  final DateTime currentMonth;

  const CalendarGrid({
    super.key,
    required this.currentMonth,
  });

  List<DateTime> _generateDays() {
    final firstDay = DateTime(currentMonth.year, currentMonth.month, 1);
    final lastDay = DateTime(currentMonth.year, currentMonth.month + 1, 0);

    // Start from Sunday
    int startWeekday = firstDay.weekday % 7; // Convert to 0=Sun
    final startDate = firstDay.subtract(Duration(days: startWeekday));

    // Generate 6 weeks of days
    final days = <DateTime>[];
    for (int i = 0; i < 42; i++) {
      days.add(startDate.add(Duration(days: i)));
    }

    // Trim unused last row if possible
    if (days.length > 35) {
      final lastRowStart = days[35];
      if (lastRowStart.month != currentMonth.month && lastDay.day <= days[34].day) {
        // We still keep 42 for consistent layout
      }
    }

    return days;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = DateTime.now();
    final days = _generateDays();
    final weekdayHeaders = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final selectedDate = ref.watch(selectedDateProvider);

    return Column(
      children: [
        // Weekday headers
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            children: weekdayHeaders.map((day) {
              final isWeekend = day == 'Sun' || day == 'Sat';
              return Expanded(
                child: Center(
                  child: Text(
                    day,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isWeekend
                          ? AppColors.weekendColor
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        // Day grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 0.85,
          ),
          itemCount: days.length,
          itemBuilder: (context, index) {
            final date = days[index];
            final isCurrentMonth = date.month == currentMonth.month;
            final isToday = _isSameDay(date, today);
            final isSelected = _isSameDay(date, selectedDate);

            return DayCell(
              date: date,
              isToday: isToday,
              isSelected: isSelected,
              isCurrentMonth: isCurrentMonth,
              onTap: () => ref.read(selectedDateProvider.notifier).state = date,
            );
          },
        ),
      ],
    );
  }
}
