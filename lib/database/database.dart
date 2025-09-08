import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> initDB() async {
    if (_db != null) return _db!;

    String path = join(await getDatabasesPath(), "fitness.db");

    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Users table
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            password TEXT NOT NULL,
            imagePath TEXT
          )
        ''');

        // Daily logs table
        await db.execute('''
          CREATE TABLE daily_logs(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId INTEGER NOT NULL,
            date TEXT NOT NULL,
            age INTEGER,
            gender TEXT,
            weight INTEGER,
            height INTEGER,
            steps INTEGER,
            exerciseMinutes INTEGER,
            caloriesFood INTEGER,
            caloriesExercise INTEGER,
            goalWeight INTEGER,
            goalCalories INTEGER,
            goal TEXT,
            FOREIGN KEY(userId) REFERENCES users(id)
          )
        ''');
      },
    );

    return _db!;
  }

  // ------------------ Users Table Methods ------------------ //

  static Future<int> insertUser({
    required String name,
    required String email,
    required String password,
    String? imagePath,
  }) async {
    final db = await initDB();
    return await db.insert("users", {
      "name": name,
      "email": email,
      "password": password,
      "imagePath": imagePath,
    });
  }

  static Future<Map<String, dynamic>?> login(String email, String password) async {
    final db = await initDB();
    final res = await db.query(
      "users",
      where: "email = ? AND password = ?",
      whereArgs: [email, password],
    );
    if (res.isNotEmpty) return res.first;
    return null;
  }

  static Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await DBHelper.initDB();
    final result = await db.query('users');
    return result;
  }

  static Future<bool> checkUserExists(String email) async {
    final db = await initDB();
    final result = await db.query(
      "users",
      where: "email = ?",
      whereArgs: [email],
    );
    return result.isNotEmpty;
  }

  static Future<Map<String, dynamic>?> getLatestDailyLog(int userId) async {
    final db = await initDB();
    final result = await db.query(
      'daily_logs',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
      limit: 1,
    );
    if (result.isNotEmpty) return result.first;
    return null;
  }

  static Future<Map<String, dynamic>?> getUserById(int userId) async {
    final db = await initDB();
    final res = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
    );

    if (res.isNotEmpty) {
      return res.first; // return the first (and only) row as Map
    }
    return null; // user not found
  }

  static Future<String?> getUserImagePath(int userId) async {
    final db = await initDB();
    final result = await db.query(
      'users',
      columns: ['imagePath'],
      where: 'id = ?',
      whereArgs: [userId],
    );
    if (result.isNotEmpty) return result.first['imagePath'] as String?;
    return null;
  }

  // ------------------ Daily Logs Methods ------------------ //

  static Future<int> insertDailyLog({
    required int userId,
    required DateTime date,
    int? age,
    String? gender,
    int? weight,
    int? height,
    int? steps,
    int? exerciseMinutes,
    int? caloriesFood,
    int? caloriesExercise,
    int? goalWeight,
    int? goalCalories,
    String? goal,
  }) async {
    final db = await initDB();
    return await db.insert("daily_logs", {
      "userId": userId,
      "date": date.toIso8601String(),
      "age": age,
      "gender": gender,
      "weight": weight,
      "height": height,
      "steps": steps,
      "exerciseMinutes": exerciseMinutes,
      "caloriesFood": caloriesFood,
      "caloriesExercise": caloriesExercise,
      "goalWeight": goalWeight,
      "goalCalories": goalCalories,
      "goal": goal,
    });
  }

  // Returns a list of maps with date and weight
  static Future<List<Map<String, dynamic>>> getWeightLogs(int userId) async {
    final db = await DBHelper.initDB(); // make sure you have initDB()

    final List<Map<String, dynamic>> result = await db.query(
      'daily_logs', // replace with your table name
      columns: ['date', 'weight'],
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date ASC', // sort by date
    );

    // Convert date from string to DateTime if stored as TEXT
    return result.map((row) {
      return {
        'date': DateTime.parse(row['date'] as String),
        'weight': row['weight'] as int,
      };
    }).toList();
  }


  static Future<List<Map<String, dynamic>>> getDailyLogs(int userId) async {
    final db = await initDB();
    return await db.query(
      "daily_logs",
      where: "userId = ?",
      whereArgs: [userId],
      orderBy: "date DESC",
    );
  }
  static Future<List<DateTime>> getLoggedDates(int userId) async {
    final db = await initDB();
    final result = await db.query(
      'daily_logs',
      columns: ['date'],
      where: 'userId = ?',
      whereArgs: [userId],
    );

    return result.map((row) {
      // assuming you stored date as TEXT in "yyyy-MM-dd" format
      return DateTime.parse(row['date'] as String);
    }).toList();
  }

}
