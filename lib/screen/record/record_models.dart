part of '../record.dart';

enum PeriodView { month, year }

class TransactionRecord {
  const TransactionRecord({
    required this.date,
    required this.isIncome,
    required this.amount,
    required this.description,
  });

  final DateTime date;
  final bool isIncome; // true = 매출(받은 돈), false = 지출(쓴 돈)
  final int amount;
  final String description;
}

class MoneySummary {
  const MoneySummary({
    required this.income,
    required this.expense,
    required this.net,
  });

  final int income;
  final int expense;
  final int net;
}

class DateRange {
  const DateRange(this.start, this.end);

  final DateTime start;
  final DateTime end;
}

DateRange buildPeriodRange(PeriodView view, DateTime selectedDate) {
  switch (view) {
    case PeriodView.month:
      final start = DateTime(selectedDate.year, selectedDate.month, 1);
      final end = DateTime(selectedDate.year, selectedDate.month + 1, 1);
      return DateRange(start, end);
    case PeriodView.year:
      final start = DateTime(selectedDate.year, 1, 1);
      final end = DateTime(selectedDate.year + 1, 1, 1);
      return DateRange(start, end);
  }
}

MoneySummary calculateSummary(
  List<TransactionRecord> items,
  DateTime start,
  DateTime end,
) {
  int income = 0;
  int expense = 0;

  for (final tx in items) {
    if (tx.date.isAfterOrAt(start) && tx.date.isBefore(end)) {
      if (tx.isIncome) {
        income += tx.amount;
      } else {
        expense += tx.amount;
      }
    }
  }

  return MoneySummary(income: income, expense: expense, net: income - expense);
}

List<TransactionRecord> filterTransactions(
  List<TransactionRecord> items,
  DateTime start,
  DateTime end,
) {
  return items
      .where((tx) => tx.date.isAfterOrAt(start) && tx.date.isBefore(end))
      .toList()
    ..sort((a, b) => b.date.compareTo(a.date));
}

String formatDateYmd(DateTime date) =>
    '${date.year}-${twoDigits(date.month)}-${twoDigits(date.day)}';

String formatCurrency(int value) {
  final s = value.toString();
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
String formatShortCurrency(int value) {
  if (value == 0) return '0';
  final sign = value > 0 ? '+' : '-';
  final absV = value.abs();
  if (absV >= 100000000) {
    final eok = absV ~/ 100000000;
    return '$sign${eok}억';
  }
  if (absV >= 10000) {
    final man = absV ~/ 10000;
    return '$sign${man}만';
  }
  return '$sign$absV';
}

String twoDigits(int value) => value.toString().padLeft(2, '0');

bool isSameDate(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

extension DateComparison on DateTime {
  bool isAfterOrAt(DateTime other) {
    return isAfter(other) || isAtSameMomentAs(other);
  }
}
