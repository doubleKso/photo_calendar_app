import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/mm_calendar_utils.dart';

class DayCell extends StatelessWidget {
  final DateTime date;
  final bool isToday;
  final bool isSelected;
  final bool isCurrentMonth;
  final VoidCallback? onTap;

  const DayCell({
    super.key,
    required this.date,
    this.isToday = false,
    this.isSelected = false,
    this.isCurrentMonth = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isWeekend = date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
    final isFullMoon = MmCalendarUtils.isFullMoon(date);
    final isNewMoon = MmCalendarUtils.isNewMoon(date);
    final hasHoliday = MmCalendarUtils.hasHoliday(date);
    final mmLabel = MmCalendarUtils.getShortMmLabel(date);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: AppColors.headerGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : isToday
                  ? LinearGradient(
                      colors: [
                        AppColors.primaryPink.withValues(alpha: 0.15),
                        AppColors.primaryLavender.withValues(alpha: 0.15),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
          color: isSelected || isToday ? null : (isFullMoon
              ? AppColors.surfacePeach.withValues(alpha: 0.5)
              : isNewMoon
                  ? AppColors.surfaceSky.withValues(alpha: 0.5)
                  : null),
          borderRadius: BorderRadius.circular(12),
          border: isToday && !isSelected
              ? Border.all(color: AppColors.primaryPink, width: 2)
              : null,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primaryPink.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Western date
            Text(
              '${date.day}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: isToday || isSelected ? FontWeight.w700 : FontWeight.w500,
                color: !isCurrentMonth
                    ? AppColors.textLight.withValues(alpha: 0.4)
                    : isSelected
                        ? Colors.white
                        : hasHoliday
                            ? AppColors.holidayColor
                            : isWeekend
                                ? AppColors.weekendColor
                                : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 1),
            // Myanmar date label
            Text(
              mmLabel,
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w400,
                color: !isCurrentMonth
                    ? AppColors.textLight.withValues(alpha: 0.3)
                    : isSelected
                        ? Colors.white.withValues(alpha: 0.8)
                        : AppColors.textLight,
              ),
            ),
            // Holiday dot
            if (hasHoliday && isCurrentMonth)
              Container(
                margin: const EdgeInsets.only(top: 2),
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : AppColors.holidayColor,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
