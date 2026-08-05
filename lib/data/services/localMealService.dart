import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/meal_model.dart';

class LocalMealService {
  static final LocalMealService _instance = LocalMealService._internal(inMemory: false);
  factory LocalMealService() => _instance;
  factory LocalMealService.testInstance() => LocalMealService._internal(inMemory: true);

  final bool _inMemory;
  LocalMealService._internal({required bool inMemory}) : _inMemory = inMemory;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<void> closeForTest() async {
    await _database?.close();
    _database = null;
  }

  Future<Database> _initDB() async {
    final String path = _inMemory
        ? inMemoryDatabasePath
        : join(await getDatabasesPath(), 'dailymeal_v2.db'); // Cambiamos a v2 por las nuevas columnas

    return await openDatabase(
      path,
      version: 3, // Subimos la versión
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE meals (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        remoteId    TEXT, 
        name        TEXT    NOT NULL,
        description TEXT,
        date        TEXT    NOT NULL,
        type        TEXT    NOT NULL,
        imagePath   TEXT,
        isSynced    INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('CREATE INDEX idx_meals_date ON meals(date)');
    await db.execute('CREATE INDEX idx_meals_type ON meals(type)');
    await db.execute('CREATE INDEX idx_meals_sync ON meals(isSynced)');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      try {
        await db.execute('ALTER TABLE meals ADD COLUMN remoteId TEXT;');
        await db.execute('ALTER TABLE meals ADD COLUMN isSynced INTEGER NOT NULL DEFAULT 0;');
        await db.execute('CREATE INDEX IF NOT EXISTS idx_meals_sync ON meals(isSynced)');
      } catch (_) {}
    }
  }

  // ─── CREATE ───────────────────────────────────────────────────────────────

  Future<int> insertMeal(Meal meal) async {
    final db = await database;
    return await db.insert(
      'meals',
      meal.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ─── READ ─────────────────────────────────────────────────────────────────

  Future<List<Meal>> getMeals() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('meals', orderBy: 'date DESC');
    return maps.map((m) => Meal.fromMap(m)).toList();
  }

  // NUEVO: Obtener solo lo que no ha subido a Supabase
  Future<List<Meal>> getUnsyncedMeals() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'meals',
      where: 'isSynced = ?',
      whereArgs: [0], // 0 es false en SQLite
    );
    return maps.map((m) => Meal.fromMap(m)).toList();
  }

  Future<List<Meal>> getMealsByDate(String isoDate) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'meals',
      where   : "date LIKE ?",
      whereArgs: ['$isoDate%'],
      orderBy : 'date ASC',
    );
    return maps.map((m) => Meal.fromMap(m)).toList();
  }

  Future<List<Meal>> getMealsByType(String type) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'meals',
      where    : 'type = ?',
      whereArgs: [type],
      orderBy  : 'date DESC',
    );
    return maps.map((m) => Meal.fromMap(m)).toList();
  }

  Future<List<Meal>> getRecentMeals({int limit = 10}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'meals',
      orderBy: 'date DESC',
      limit  : limit,
    );
    return maps.map((m) => Meal.fromMap(m)).toList();
  }

  Future<List<Meal>> getMealsByDateRange(DateTime from, DateTime to) async {
    final db = await database;
    final String fromStr = from.toIso8601String();
    final String toStr   = to.toIso8601String();

    final List<Map<String, dynamic>> maps = await db.query(
      'meals',
      where    : 'date >= ? AND date <= ?',
      whereArgs: [fromStr, toStr],
      orderBy  : 'date ASC',
    );
    return maps.map((m) => Meal.fromMap(m)).toList();
  }

  // ─── UPDATE ───────────────────────────────────────────────────────────────

  Future<int> updateMeal(Meal meal) async {
    final db = await database;
    return await db.update(
      'meals',
      meal.toMap(),
      where    : 'id = ?',
      whereArgs: [meal.id],
    );
  }

  // ─── DELETE ───────────────────────────────────────────────────────────────

  Future<int> deleteMeal(int id) async {
    final db = await database;
    return await db.delete(
      'meals',
      where    : 'id = ?',
      whereArgs: [id],
    );
  }

  // ─── STATS ────────────────────────────────────────────────────────────────

  Future<Map<String, int>> getMealCountByType({int days = 7}) async {
    final db   = await database;
    final from = DateTime.now().subtract(Duration(days: days)).toIso8601String();

    final List<Map<String, dynamic>> result = await db.rawQuery('''
      SELECT type, COUNT(*) as count
      FROM meals
      WHERE date >= ?
      GROUP BY type
    ''', [from]);

    return {for (var row in result) row['type'] as String: row['count'] as int};
  }
}