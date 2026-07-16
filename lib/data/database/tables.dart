import 'package:drift/drift.dart';

class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 40)();

  /// ARGB color value, e.g. 0xFF26A69A
  IntColumn get colorValue => integer()();

  /// String key mapped to a const IconData in core/constants/category_icons.dart.
  /// We store a key (not a codePoint) so release builds keep icon tree-shaking.
  TextColumn get iconKey => text()();

  BoolColumn get isPreset => boolean().withDefault(const Constant(false))();
}

class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  RealColumn get amount => real()();
  IntColumn get categoryId => integer().references(Categories, #id)();
  DateTimeColumn get date => dateTime()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Simple key-value store for app preferences (currency, theme).
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
