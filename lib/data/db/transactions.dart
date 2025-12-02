part of 'app_database.dart';

class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();

  DateTimeColumn get date => dateTime()();

  BoolColumn get isIncome => boolean()();

  IntColumn get amount => integer()();

  TextColumn get description => text()();

  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}
