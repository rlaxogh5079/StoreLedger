import 'package:flutter/material.dart';
import 'package:storeledger/data/transaction_repository.dart' hide MoneySummary;

part 'record/record_models.dart';
part 'record/record_controls.dart';
part 'record/record_calendar.dart';
part 'record/record_views.dart';

class RecordPage extends StatefulWidget {
  const RecordPage({
    Key? key,
    required this.repository,
    required this.reloadTick,
  }) : super(key: key);

  final TransactionRepository repository;
  final ValueNotifier<int> reloadTick;

  @override
  State<RecordPage> createState() => _RecordPageState();
}

class _RecordPageState extends State<RecordPage> {
  DateTime _focusedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );
  DateTime _selectedDate = DateTime.now();
  PeriodView _view = PeriodView.month;
  List<TransactionRecord> _transactions = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.reloadTick.addListener(_loadTransactions);
    _loadTransactions();
  }

  @override
  void dispose() {
    widget.reloadTick.removeListener(_loadTransactions);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isTablet = MediaQuery.of(context).size.shortestSide >= 600;
    final horizontalPadding = isTablet ? 32.0 : 16.0;

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(child: Text('데이터를 불러오지 못했습니다: $_error'));
    }
    if (_transactions.isEmpty) {
      return const Center(child: Text('거래 데이터가 없습니다.'));
    }

    final periodRange = buildPeriodRange(_view, _selectedDate);
    final summary = calculateSummary(
      _transactions,
      periodRange.start,
      periodRange.end,
    );
    final periodTransactions = filterTransactions(
      _transactions,
      periodRange.start,
      periodRange.end,
    );

    final selectedDayRange = DateRange(
      DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day),
      DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day + 1),
    );
    final dailySummary = calculateSummary(
      _transactions,
      selectedDayRange.start,
      selectedDayRange.end,
    );
    final dailyTransactions = filterTransactions(
      _transactions,
      selectedDayRange.start,
      selectedDayRange.end,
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
          PeriodSelector(
            view: _view,
            onChanged: (value) => setState(() => _view = value),
          ),
          const SizedBox(height: 16),
          PeriodHeader(
            view: _view,
            focusedMonth: _focusedMonth,
            selectedDate: _selectedDate,
            onPrev: _goToPreviousPeriod,
            onNext: _goToNextPeriod,
          ),
          const SizedBox(height: 8),
          RecordCalendar(
            view: _view,
            focusedMonth: _focusedMonth,
            selectedDate: _selectedDate,
            summaryForDay: _summaryForDay,
            summaryForMonth: _summaryForMonth,
            onDaySelected: _handleDaySelected,
            onMonthSelectedFromYear: _handleMonthSelectedFromYear,
          ),
          const SizedBox(height: 24),
          SummaryStrip(summary: summary),
          const SizedBox(height: 16),
          if (_view == PeriodView.month)
            SelectedDateSection(
              selectedDate: selectedDayRange.start,
              summary: dailySummary,
              transactions: dailyTransactions,
            )
          else
            TransactionListView(transactions: periodTransactions),
        ],
      ),
    );
  }

  MoneySummary _summaryForDay(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return calculateSummary(_transactions, start, end);
  }

  MoneySummary _summaryForMonth(DateTime month) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);
    return calculateSummary(_transactions, start, end);
  }

  void _handleDaySelected(DateTime date) {
    setState(() {
      _selectedDate = date;
    });
  }

  void _handleMonthSelectedFromYear(DateTime month) {
    setState(() {
      _selectedDate = month;
      _focusedMonth = month;
      _view = PeriodView.month;
    });
  }

  void _goToPreviousPeriod() {
    setState(() {
      if (_view == PeriodView.year) {
        _selectedDate = DateTime(_selectedDate.year - 1, 1, 1);
        _focusedMonth = DateTime(_selectedDate.year, _focusedMonth.month, 1);
      } else {
        _focusedMonth = DateTime(
          _focusedMonth.year,
          _focusedMonth.month - 1,
          1,
        );
        _selectedDate = _focusedMonth;
      }
    });
  }

  void _goToNextPeriod() {
    setState(() {
      if (_view == PeriodView.year) {
        _selectedDate = DateTime(_selectedDate.year + 1, 1, 1);
        _focusedMonth = DateTime(_selectedDate.year, _focusedMonth.month, 1);
      } else {
        _focusedMonth = DateTime(
          _focusedMonth.year,
          _focusedMonth.month + 1,
          1,
        );
        _selectedDate = _focusedMonth;
      }
    });
  }

  Future<void> _loadTransactions() async {
    try {
      final items = await widget.repository.fetchRange(
        DateTime(2000, 1, 1),
        DateTime(2100, 1, 1),
      );
      setState(() {
        _transactions = items
            .map(
              (tx) => TransactionRecord(
                date: tx.date,
                isIncome: tx.isIncome,
                amount: tx.amount,
                description: tx.description,
              ),
            )
            .toList();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }
}
