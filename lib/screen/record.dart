import 'package:flutter/material.dart';

enum _PeriodView { month, year }

class RecordPage extends StatefulWidget {
  const RecordPage({Key? key}) : super(key: key);

  @override
  State<RecordPage> createState() => _RecordPageState();
}

class _Transaction {
  final DateTime date;
  final bool isIncome; // true = 매출(받은 돈), false = 지출(쓴 돈)
  final int amount;
  final String description;

  _Transaction({
    required this.date,
    required this.isIncome,
    required this.amount,
    required this.description,
  });
}

class _RecordPageState extends State<RecordPage> {
  DateTime _focusedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );
  DateTime _selectedDate = DateTime.now();
  _PeriodView _view = _PeriodView.month; // 기본: 월 뷰

  // 샘플 데이터 (2025년 11월 기준)
  final List<_Transaction> _transactions = [
    _Transaction(
      date: DateTime(2025, 11, 10),
      isIncome: true,
      amount: 250000,
      description: '과일 매장 판매',
    ),
    _Transaction(
      date: DateTime(2025, 11, 10),
      isIncome: false,
      amount: 80000,
      description: '도매시장 구매',
    ),
    _Transaction(
      date: DateTime(2025, 11, 11),
      isIncome: true,
      amount: 320000,
      description: '배달 앱 주문',
    ),
    _Transaction(
      date: DateTime(2025, 11, 12),
      isIncome: false,
      amount: 50000,
      description: '포장재 구입',
    ),
    _Transaction(
      date: DateTime(2025, 11, 13),
      isIncome: true,
      amount: 410000,
      description: '매장 판매',
    ),
    _Transaction(
      date: DateTime(2025, 11, 13),
      isIncome: false,
      amount: 120000,
      description: '과일 도매',
    ),
    _Transaction(
      date: DateTime(2025, 11, 18),
      isIncome: true,
      amount: 510000,
      description: '매장 판매',
    ),
    _Transaction(
      date: DateTime(2025, 11, 20),
      isIncome: false,
      amount: 90000,
      description: '기타 비용',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bool isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    final horizontalPadding = isTablet ? 32.0 : 16.0;

    final periodRange = _getPeriodRange();
    final summary = _calculateSummary(periodRange.start, periodRange.end);
    final periodTransactions = _filterTransactions(
      periodRange.start,
      periodRange.end,
    );

    // 선택된 날짜 기준 데일리 범위/요약/내역 (월 뷰에서 사용)
    final DateTime selectedDayStart = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    final DateTime selectedDayEnd = selectedDayStart.add(
      const Duration(days: 1),
    );
    final dailySummary = _calculateSummary(selectedDayStart, selectedDayEnd);
    final dailyTransactions = _filterTransactions(
      selectedDayStart,
      selectedDayEnd,
    );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        16,
        horizontalPadding,
        24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPeriodSelector(),
          const SizedBox(height: 16),
          _buildHeader(),
          const SizedBox(height: 8),
          _buildCalendar(),
          const SizedBox(height: 24),

          // 상단 요약: 현재 뷰 기준 (월 전체 / 년 전체)
          _buildSummaryRow(summary),
          const SizedBox(height: 16),

          // 월 뷰: 선택한 날짜 상세 / 년 뷰: 연도 전체 내역
          if (_view == _PeriodView.month)
            _buildSelectedDateSection(
              selectedDayStart,
              dailySummary,
              dailyTransactions,
            )
          else
            _buildTransactionList(periodTransactions),
        ],
      ),
    );
  }

  // ─────────────────────────────
  // 상단: 월 / 년 선택
  // ─────────────────────────────
  Widget _buildPeriodSelector() {
    return SegmentedButton<_PeriodView>(
      segments: const [
        ButtonSegment(
          value: _PeriodView.month,
          label: Text('월'),
          icon: Icon(Icons.calendar_view_month),
        ),
        ButtonSegment(
          value: _PeriodView.year,
          label: Text('년'),
          icon: Icon(Icons.date_range),
        ),
      ],
      selected: {_view},
      onSelectionChanged: (set) {
        setState(() {
          _view = set.first;
        });
      },
    );
  }

  // ─────────────────────────────
  // 헤더: 월 → "YYYY년 M월", 년 → "YYYY년"
  // ─────────────────────────────
  Widget _buildHeader() {
    if (_view == _PeriodView.year) {
      final year = _selectedDate.year;
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$year년',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Row(
            children: [
              IconButton(
                onPressed: () {
                  setState(() {
                    _selectedDate = DateTime(_selectedDate.year - 1, 1, 1);
                    _focusedMonth = DateTime(
                      _selectedDate.year,
                      _focusedMonth.month,
                      1,
                    );
                  });
                },
                icon: const Icon(Icons.chevron_left),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    _selectedDate = DateTime(_selectedDate.year + 1, 1, 1);
                    _focusedMonth = DateTime(
                      _selectedDate.year,
                      _focusedMonth.month,
                      1,
                    );
                  });
                },
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      );
    } else {
      final year = _focusedMonth.year;
      final month = _focusedMonth.month;
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$year년 $month월',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Row(
            children: [
              IconButton(
                onPressed: () {
                  setState(() {
                    _focusedMonth = DateTime(
                      _focusedMonth.year,
                      _focusedMonth.month - 1,
                      1,
                    );
                    _selectedDate = DateTime(
                      _focusedMonth.year,
                      _focusedMonth.month,
                      1,
                    );
                  });
                },
                icon: const Icon(Icons.chevron_left),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    _focusedMonth = DateTime(
                      _focusedMonth.year,
                      _focusedMonth.month + 1,
                      1,
                    );
                    _selectedDate = DateTime(
                      _focusedMonth.year,
                      _focusedMonth.month,
                      1,
                    );
                  });
                },
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      );
    }
  }

  // ─────────────────────────────
  // 뷰 타입에 따라 다른 캘린더 UI
  // ─────────────────────────────
  Widget _buildCalendar() {
    switch (_view) {
      case _PeriodView.month:
        return _buildMonthGridCalendar();
      case _PeriodView.year:
        return _buildYearGridCalendar();
    }
  }

  // ─────────────────────────────
  // MONTH GRID (월 뷰) + 날짜별 "순이익"만 표시
  // ─────────────────────────────
  Widget _buildMonthGridCalendar() {
    final firstDayOfMonth = DateTime(
      _focusedMonth.year,
      _focusedMonth.month,
      1,
    );
    final daysInMonth = DateTime(
      _focusedMonth.year,
      _focusedMonth.month + 1,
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
            _CalendarWeekdayLabel('일'),
            _CalendarWeekdayLabel('월'),
            _CalendarWeekdayLabel('화'),
            _CalendarWeekdayLabel('수'),
            _CalendarWeekdayLabel('목'),
            _CalendarWeekdayLabel('금'),
            _CalendarWeekdayLabel('토'),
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
                _focusedMonth.year,
                _focusedMonth.month,
                dayNumber,
              );
              final isSelected = _isSameDate(date, _selectedDate);
              final isToday = _isSameDate(date, today);

              // 해당 날짜의 일일 요약 (매출/지출/순이익)
              final dailySummary = _calculateSummary(
                DateTime(date.year, date.month, date.day),
                DateTime(date.year, date.month, date.day + 1),
              );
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
                  onTap: () {
                    setState(() {
                      _selectedDate = date;
                    });
                  },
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
                              _formatShortCurrency(net),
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

  // ─────────────────────────────
  // YEAR GRID (년 뷰: 12개월 선택 + 월별 순이익 표시)
  // ─────────────────────────────
  Widget _buildYearGridCalendar() {
    final year = _selectedDate.year;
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
            _selectedDate.year == year && _selectedDate.month == month;

        final date = DateTime(year, month, 1);
        final monthRange = _DateRange(
          DateTime(year, month, 1),
          DateTime(year, month + 1, 1),
        );
        final summary = _calculateSummary(monthRange.start, monthRange.end);
        final hasData = summary.income > 0 || summary.expense > 0;

        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedDate = date;
              _focusedMonth = date;
              _view = _PeriodView.month; // 월 뷰로 전환
            });
          },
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
                    _formatShortCurrency(summary.net),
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

  // ─────────────────────────────
  // 상단 요약 카드 (매출 / 지출 / 순이익) - 기간 기준(월/년)
  // ─────────────────────────────
  Widget _buildSummaryRow(_Summary summary) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            title: '매출',
            amount: summary.income,
            color: Colors.green.shade600,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            title: '지출',
            amount: summary.expense,
            color: Colors.red.shade400,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            title: '순이익',
            amount: summary.net,
            color: Colors.blue.shade600,
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────
  // 월 뷰: 선택된 날짜의 상세 요약 + 거래 내역
  // ─────────────────────────────
  Widget _buildSelectedDateSection(
    DateTime day,
    _Summary dailySummary,
    List<_Transaction> dailyItems,
  ) {
    final dateLabel = '${day.year}-${_two(day.month)}-${_two(day.day)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '선택한 날짜: $dateLabel',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),

        // 선택한 날짜의 간단 요약
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                title: '매출',
                amount: dailySummary.income,
                color: Colors.green.shade600,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                title: '지출',
                amount: dailySummary.expense,
                color: Colors.red.shade400,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                title: '순이익',
                amount: dailySummary.net,
                color: Colors.blue.shade600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        const Text(
          '해당 날짜 거래 내역',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),

        if (dailyItems.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              '선택한 날짜에는 기록된 매출/지출이 없습니다.',
              style: TextStyle(color: Colors.black54),
            ),
          )
        else
          Card(
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: dailyItems.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final tx = dailyItems[index];
                final isIncome = tx.isIncome;
                final sign = isIncome ? '+' : '-';
                final color = isIncome
                    ? Colors.green.shade700
                    : Colors.red.shade700;

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: color.withOpacity(0.1),
                    child: Icon(
                      isIncome ? Icons.arrow_upward : Icons.arrow_downward,
                      color: color,
                    ),
                  ),
                  title: Text(tx.description),
                  trailing: Text(
                    '$sign${_formatCurrency(tx.amount)}',
                    style: TextStyle(color: color, fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  // ─────────────────────────────
  // 년 뷰: 연 전체 거래 내역 (날짜별 그룹)
  // ─────────────────────────────
  Widget _buildTransactionList(List<_Transaction> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '연간 거래 내역',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              '해당 기간에는 기록된 매출/지출이 없습니다.',
              style: TextStyle(color: Colors.black54),
            ),
          )
        else
          _buildGroupedTransactionList(items),
      ],
    );
  }

  Widget _buildGroupedTransactionList(List<_Transaction> items) {
    final Map<DateTime, List<_Transaction>> grouped = {};
    for (final tx in items) {
      final key = DateTime(tx.date.year, tx.date.month, tx.date.day);
      grouped.putIfAbsent(key, () => []).add(tx);
    }

    final dates = grouped.keys.toList()
      ..sort((a, b) => b.compareTo(a)); // 최신 날짜가 위로

    return Column(
      children: [
        for (final date in dates) ...[
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Row(
              children: [
                Text(
                  '${date.year}-${_two(date.month)}-${_two(date.day)}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Card(
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: grouped[date]!.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final tx = grouped[date]![index];
                final isIncome = tx.isIncome;
                final sign = isIncome ? '+' : '-';
                final color = isIncome
                    ? Colors.green.shade700
                    : Colors.red.shade700;

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: color.withOpacity(0.1),
                    child: Icon(
                      isIncome ? Icons.arrow_upward : Icons.arrow_downward,
                      color: color,
                    ),
                  ),
                  title: Text(tx.description),
                  trailing: Text(
                    '$sign${_formatCurrency(tx.amount)}',
                    style: TextStyle(color: color, fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  // ─────────────────────────────
  // 기간 구하기 (월/년)
  // ─────────────────────────────
  _DateRange _getPeriodRange() {
    switch (_view) {
      case _PeriodView.month:
        final start = DateTime(_selectedDate.year, _selectedDate.month, 1);
        final end = DateTime(_selectedDate.year, _selectedDate.month + 1, 1);
        return _DateRange(start, end);

      case _PeriodView.year:
        final start = DateTime(_selectedDate.year, 1, 1);
        final end = DateTime(_selectedDate.year + 1, 1, 1);
        return _DateRange(start, end);
    }
  }

  _Summary _calculateSummary(DateTime start, DateTime end) {
    int income = 0;
    int expense = 0;

    for (final tx in _transactions) {
      if (tx.date.isAfterOrAt(start) && tx.date.isBefore(end)) {
        if (tx.isIncome) {
          income += tx.amount;
        } else {
          expense += tx.amount;
        }
      }
    }

    return _Summary(income: income, expense: expense, net: income - expense);
  }

  List<_Transaction> _filterTransactions(DateTime start, DateTime end) {
    return _transactions
        .where((tx) => tx.date.isAfterOrAt(start) && tx.date.isBefore(end))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  bool _isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _two(int v) => v.toString().padLeft(2, '0');

  String _formatCurrency(int v) {
    final s = v.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final revIndex = s.length - i;
      buffer.write(s[i]);
      if (revIndex > 1 && revIndex % 3 == 1) {
        buffer.write(',');
      }
    }
    return '₩ ${buffer.toString()}';
  }

  // 캘린더 안에 넣을 짧은 금액 표시 (예: +12만 / -3만)
  String _formatShortCurrency(int v) {
    if (v == 0) return '0';
    final sign = v > 0 ? '+' : '-';
    final absV = v.abs();
    if (absV >= 10000) {
      final man = absV ~/ 10000;
      return '$sign${man}만';
    } else {
      return '$sign$absV';
    }
  }
}

class _Summary {
  final int income;
  final int expense;
  final int net;

  _Summary({required this.income, required this.expense, required this.net});
}

class _DateRange {
  final DateTime start;
  final DateTime end;

  _DateRange(this.start, this.end);
}

class _CalendarWeekdayLabel extends StatelessWidget {
  final String label;

  const _CalendarWeekdayLabel(this.label, {Key? key}) : super(key: key);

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

class _SummaryCard extends StatelessWidget {
  final String title;
  final int amount;
  final Color color;

  const _SummaryCard({
    Key? key,
    required this.title,
    required this.amount,
    required this.color,
  }) : super(key: key);

  String _formatCurrency(int v) {
    final s = v.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final revIndex = s.length - i;
      buffer.write(s[i]);
      if (revIndex > 1 && revIndex % 3 == 1) {
        buffer.write(',');
      }
    }
    return '₩ ${buffer.toString()}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 8),
            Text(
              _formatCurrency(amount),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension on DateTime {
  bool isAfterOrAt(DateTime other) {
    return isAfter(other) || isAtSameMomentAs(other);
  }
}
