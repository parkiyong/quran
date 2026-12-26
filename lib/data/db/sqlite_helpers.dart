import 'package:sqlite3/sqlite3.dart';

T withSqliteDb<T>(
  String dbPath,
  T Function(Database db) action, {
  OpenMode mode = OpenMode.readOnly,
}) {
  final db = sqlite3.open(dbPath, mode: mode);
  try {
    return action(db);
  } finally {
    db.dispose();
  }
}
