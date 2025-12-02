part of '../record.dart';

class PeriodSelector extends StatelessWidget {
  const PeriodSelector({
    Key? key,
    required this.view,
    required this.onChanged,
  }) : super(key: key);

  final PeriodView view;
  final ValueChanged<PeriodView> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<PeriodView>(
      segments: const [
        ButtonSegment(
          value: PeriodView.month,
          label: Text('월'),
          icon: Icon(Icons.calendar_view_month),
        ),
        ButtonSegment(
          value: PeriodView.year,
          label: Text('년'),
          icon: Icon(Icons.date_range),
        ),
      ],
      selected: {view},
      onSelectionChanged: (set) => onChanged(set.first),
    );
  }
}

class PeriodHeader extends StatelessWidget {
  const PeriodHeader({
    Key? key,
    required this.view,
    required this.focusedMonth,
    required this.selectedDate,
    required this.onPrev,
    required this.onNext,
  }) : super(key: key);

  final PeriodView view;
  final DateTime focusedMonth;
  final DateTime selectedDate;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final isYear = view == PeriodView.year;
    final title = isYear
        ? '${selectedDate.year}년'
        : '${focusedMonth.year}년 ${focusedMonth.month}월';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Row(
          children: [
            IconButton(
              onPressed: onPrev,
              icon: const Icon(Icons.chevron_left),
            ),
            IconButton(
              onPressed: onNext,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ],
    );
  }
}
