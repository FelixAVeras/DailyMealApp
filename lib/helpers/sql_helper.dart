import 'package:dailymeal/models/meal_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'food_tracker.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE food_entries(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            description TEXT,
            datetime TEXT,
            imagePath TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertFood(Mealmodel entry) async {
    final db = await database;
    return await db.insert('food_entries', entry.toMap());
  }

  Future<List<Mealmodel>> getFoods() async {
    final db = await database;
    final res = await db.query('food_entries', orderBy: 'datetime DESC');
    return res.map((e) => Mealmodel.fromMap(e)).toList();
  }

  Future<int> updateFood(Mealmodel entry) async {
    final db = await database;
    return await db.update(
      'food_entries',
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  Future<int> deleteFood(int id) async {
    final db = await database;
    return await db.delete('food_entries', where: 'id = ?', whereArgs: [id]);
  }
}
