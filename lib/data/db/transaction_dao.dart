part of 'app_database.dart';

class MonthlyNet {
  const MonthlyNet({
    required this.month,
    required this.income,
    required this.expense,
  });

  final DateTime month;
  final int income;
  final int expense;

  int get net => income - expense;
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

@DriftAccessor(tables: [Transactions])
class TransactionDao extends DatabaseAccessor<AppDatabase>
    with _$TransactionDaoMixin {
  TransactionDao(AppDatabase db) : super(db);

  Future<int> insertTransaction(TransactionsCompanion entry) =>
      into(transactions).insert(entry);

  Future<void> deleteById(int id) =>
      (delete(transactions)..where((tbl) => tbl.id.equals(id))).go();

  Future<List<Transaction>> fetchRange(DateTime start, DateTime end) {
    return (select(transactions)
          ..where((tbl) => tbl.date.isBetweenValues(start, end))
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.date)]))
        .get();
  }

  Future<MoneySummary> summary(DateTime start, DateTime end) async {
    final incomeExp = await customSelect(
      '''
      SELECT
        SUM(CASE WHEN is_income = 1 THEN amount ELSE 0 END) AS income,
        SUM(CASE WHEN is_income = 0 THEN amount ELSE 0 END) AS expense
      FROM transactions
      WHERE date >= ? AND date < ?
      ''',
      variables: [Variable(start), Variable(end)],
      readsFrom: {transactions},
    ).getSingle();

    final income = incomeExp.data['income'] as int? ?? 0;
    final expense = incomeExp.data['expense'] as int? ?? 0;
    return MoneySummary(income: income, expense: expense, net: income - expense);
  }

  Future<List<MonthlyNet>> monthlyNet({int months = 12}) async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month - months + 1, 1);
    final rows = await customSelect(
      '''
      SELECT
        CAST(strftime('%Y', date) AS INT) AS y,
        CAST(strftime('%m', date) AS INT) AS m,
        SUM(CASE WHEN is_income = 1 THEN amount ELSE 0 END) AS income,
        SUM(CASE WHEN is_income = 0 THEN amount ELSE 0 END) AS expense
      FROM transactions
      WHERE date >= ?
      GROUP BY y, m
      ORDER BY y, m
      ''',
      variables: [Variable(start)],
      readsFrom: {transactions},
    ).get();

    return rows.map((row) {
      final year = row.data['y'] as int? ?? now.year;
      final month = row.data['m'] as int? ?? now.month;
      return MonthlyNet(
        month: DateTime(year, month, 1),
        income: row.data['income'] as int? ?? 0,
        expense: row.data['expense'] as int? ?? 0,
      );
    }).toList();
  }
}
