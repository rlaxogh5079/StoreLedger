import 'package:storeledger/data/db/app_database.dart';

class TransactionRepository {
  TransactionRepository(this.db);

  final AppDatabase db;

  TransactionDao get _dao => db.transactionDao;

  Future<int> addTransaction({
    required DateTime date,
    required bool isIncome,
    required int amount,
    required String description,
  }) {
    return _dao.insertTransaction(
      TransactionsCompanion.insert(
        date: date,
        isIncome: isIncome,
        amount: amount,
        description: description,
      ),
    );
  }

  Future<void> deleteById(int id) => _dao.deleteById(id);

  Future<List<Transaction>> fetchRange(DateTime start, DateTime end) =>
      _dao.fetchRange(start, end);

  Future<MoneySummary> summary(DateTime start, DateTime end) =>
      _dao.summary(start, end);

  Future<List<MonthlyNet>> monthlyNet({int months = 12}) =>
      _dao.monthlyNet(months: months);

  Future<void> seedIfEmpty(List<TransactionsCompanion> seeds) async {
    final exists = await (db.select(db.transactions).getSingleOrNull());
    if (exists != null) return;

    for (final seed in seeds) {
      await _dao.insertTransaction(seed);
    }
  }
}
