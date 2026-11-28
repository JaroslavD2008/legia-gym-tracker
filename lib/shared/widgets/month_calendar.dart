import 'package:flutter/material.dart';

import '../../core/utilities/date_utils.dart';
import '../labels.dart';

/// Visual style of a single calendar day.
class CalendarDayStyle {
  const CalendarDayStyle({this.fill, this.border, this.dot, this.textColor});
  final Color? fill;
  final Color? border;
  final Color? dot;
  final Color? textColor;
}

/// A month grid (Monday first) with month navigation.
class MonthCalendar extends StatelessWidget {
  const MonthCalendar({
    super.key,
    required this.month,
    required this.onMonthChanged,
    required this.styleFor,
    this.onDayTap,
    this.selected,
  });

  final DateTime month;
  final ValueChanged<DateTime> onMonthChanged;
  final CalendarDayStyle Function(DateTime day) styleFor;
  final ValueChanged<DateTime>? onDayTap;
  final DateTime? selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final first = startOfMonth(month);
    final leading = first.weekday - 1;
    final days = daysInMonth(first);
    final cells = ((leading + days) / 7).ceil() * 7;
    final todayDate = today();
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => onMonthChanged(DateTime(first.year, first.month - 1)),
            ),
            Expanded(
              child: Text(
                fmtMonthYear(context, first),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () => onMonthChanged(DateTime(first.year, first.month + 1)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (var i = 1; i <= 7; i++)
              Expanded(
                child: Center(
                  child: Text(
                    weekdayShort(context, i),
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7, mainAxisSpacing: 4, crossAxisSpacing: 4),
          itemCount: cells,
          itemBuilder: (context, i) {
            final dayNum = i - leading + 1;
            if (dayNum < 1 || dayNum > days) return const SizedBox.shrink();
            final day = DateTime(first.year, first.month, dayNum);
            final style = styleFor(day);
            final isToday = day == todayDate;
            final isSelected = selected != null && isSameDay(selected!, day);
            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onDayTap == null ? null : () => onDayTap!(day),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: style.fill,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? theme.colorScheme.onSurface
                        : (style.border ?? (isToday ? theme.colorScheme.primary : Colors.transparent)),
                    width: isSelected || isToday ? 2 : 1.4,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text(
                      '$dayNum',
                      style: TextStyle(
                        fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                        color: style.textColor ?? theme.colorScheme.onSurface,
                      ),
                    ),
                    if (style.dot != null)
                      Positioned(
                        bottom: 5,
                        child: Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(color: style.dot, shape: BoxShape.circle),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
