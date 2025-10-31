import 'package:sqflite/sqflite.dart' as sql;
import 'package:path/path.dart' as path;
import '../models/mood_entry.dart';

class DBHelper {
  static Future<sql.Database> database() async {
    final dbPath = await sql.getDatabasesPath();
    return sql.openDatabase(
      path.join(dbPath, 'mood_tracker.db'),
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE mood_entries(id INTEGER PRIMARY KEY AUTOINCREMENT, moodRating INTEGER, activities TEXT, date TEXT)',
        );
      },
      version: 1,
    );
  }

  static Future<void> insert(MoodEntry entry) async {
    final db = await DBHelper.database();
    await db.insert(
      'mood_entries',
      entry.toMap(),
      conflictAlgorithm: sql.ConflictAlgorithm.replace,
    );
  }

  static Future<List<MoodEntry>> getEntries() async {
    final db = await DBHelper.database();
    final List<Map<String, dynamic>> maps = await db.query(
      'mood_entries',
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) {
      return MoodEntry(
        id: maps[i]['id'],
        moodRating: maps[i]['moodRating'],
        activities: maps[i]['activities'],
        date: DateTime.parse(maps[i]['date']),
      );
    });
  }
}
