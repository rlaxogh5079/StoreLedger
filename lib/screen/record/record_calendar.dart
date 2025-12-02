part of '../record.dart';

class RecordCalendar extends StatelessWidget {
  const RecordCalendar({
    Key? key,
    required this.view,
    required this.focusedMonth,
    required this.selectedDate,
    required this.summaryForDay,
    required this.summaryForMonth,
    required this.onDaySelected,
    required this.onMonthSelectedFromYear,
  }) : super(key: key);

  final PeriodView view;
  final DateTime focusedMonth;
  final DateTime selectedDate;
  final MoneySummary Function(DateTime date) summaryForDay;
  final MoneySummary Function(DateTime month) summaryForMonth;
  final ValueChanged<DateTime> onDaySelected;
  final ValueChanged<DateTime> onMonthSelectedFromYear;

  @override
  Widget build(BuildContext context) {
    switch (view) {
      case PeriodView.month:
        return MonthGridCalendar(
          focusedMonth: focusedMonth,
          selectedDate: selectedDate,
          summaryForDay: summaryForDay,
          onDaySelected: onDaySelected,
        );
      case PeriodView.year:
        return YearGridCalendar(
          selectedDate: selectedDate,
          summaryForMonth: summaryForMonth,
          onMonthSelected: onMonthSelectedFromYear,
        );
    }
  }
}

class MonthGridCalendar extends StatelessWidget {
  const MonthGridCalendar({
    Key? key,
    required this.focusedMonth,
    required this.selectedDate,
    required this.summaryForDay,
    required this.onDaySelected,
  }) : super(key: key);

  final DateTime focusedMonth;
  final DateTime selectedDate;
  final MoneySummary Function(DateTime date) summaryForDay;
  final ValueChanged<DateTime> onDaySelected;

  @override
  Widget build(BuildContext context) {
    final firstDayOfMonth = DateTime(
      focusedMonth.year,
      focusedMonth.month,
      1,
    );
    final daysInMonth = DateTime(
      focusedMonth.year,
      focusedMonth.month + 1,
      0,
    ).day;

    final startWeekday = (firstDayOfMonth.weekday % 7); // 0=일,1=월,...6=토
    final totalCells = startWeekday + daysInMonth;
    final rows = (totalCells / 7).ceil();

    final today = DateTime.now();

    return Column(
      children: [
        Row(
          children: const [
            CalendarWeekdayLabel('일'),
            CalendarWeekdayLabel('월'),
            CalendarWeekdayLabel('화'),
            CalendarWeekdayLabel('수'),
            CalendarWeekdayLabel('목'),
            CalendarWeekdayLabel('금'),
            CalendarWeekdayLabel('토'),
          ],
        ),
        const SizedBox(height: 4),
        for (int row = 0; row < rows; row++)
          Row(
            children: List.generate(7, (col) {
              final cellIndex = row * 7 + col;
              final dayNumber = cellIndex - startWeekday + 1;

              if (dayNumber < 1 || dayNumber > daysInMonth) {
                return const Expanded(child: SizedBox(height: 56));
              }

              final date = DateTime(
                focusedMonth.year,
                focusedMonth.month,
                dayNumber,
              );
              final isSelected = isSameDate(date, selectedDate);
              final isToday = isSameDate(date, today);

              final dailySummary = summaryForDay(date);
              final net = dailySummary.net;
              final hasData =
                  dailySummary.income > 0 || dailySummary.expense > 0;

              Color netColor;
              if (net > 0) {
                netColor = Colors.green.shade600;
              } else if (net < 0) {
                netColor = Colors.red.shade600;
              } else {
                netColor = Colors.black45;
              }

              return Expanded(
                child: GestureDetector(
                  onTap: () => onDaySelected(date),
                  child: Container(
                    height: 56,
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF79C783).withOpacity(0.2)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: isToday
                          ? Border.all(
                              color: const Color(0xFF79C783),
                              width: 1.5,
                            )
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$dayNumber',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: hasData ? Colors.black87 : Colors.black54,
                          ),
                        ),
                        if (hasData)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              formatShortCurrency(net),
                              style: TextStyle(
                                fontSize: 10,
                                color: netColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
      ],
    );
  }
}

class YearGridCalendar extends StatelessWidget {
  const YearGridCalendar({
    Key? key,
    required this.selectedDate,
    required this.summaryForMonth,
    required this.onMonthSelected,
  }) : super(key: key);

  final DateTime selectedDate;
  final MoneySummary Function(DateTime month) summaryForMonth;
  final ValueChanged<DateTime> onMonthSelected;

  @override
  Widget build(BuildContext context) {
    final year = selectedDate.year;
    final months = List<int>.generate(12, (index) => index + 1);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: months.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 2.4,
      ),
      itemBuilder: (context, index) {
        final month = months[index];
        final isSelected =
            selectedDate.year == year && selectedDate.month == month;

        final date = DateTime(year, month, 1);
        final summary = summaryForMonth(date);
        final hasData = summary.income > 0 || summary.expense > 0;

        return GestureDetector(
          onTap: () => onMonthSelected(date),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFF79C783).withOpacity(0.2)
                  : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF79C783)
                    : Colors.grey.withOpacity(0.3),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$month월',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                if (hasData)
                  Text(
                    formatShortCurrency(summary.net),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: summary.net >= 0
                          ? Colors.green.shade700
                          : Colors.red.shade700,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class CalendarWeekdayLabel extends StatelessWidget {
  const CalendarWeekdayLabel(this.label, {Key? key}) : super(key: key);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SizedBox(
        height: 24,
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
        ),
      ),
    );
  }
}
