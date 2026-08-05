import 'package:dailymeal/data/models/meal_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBService {
  // ─── Singleton (producción) ───────────────────────────────────────────────
  static final DBService _instance = DBService._internal(inMemory: false);
  factory DBService() => _instance;

  // ─── Constructor de test (BD en memoria, aislada por instancia) ───────────
  /// Usar SOLO en tests: `DBService.testInstance()`
  factory DBService.testInstance() => DBService._internal(inMemory: true);

  final bool _inMemory;
  DBService._internal({required bool inMemory}) : _inMemory = inMemory;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  /// Cierra y libera la BD. Usar en tearDown() de tests.
  Future<void> closeForTest() async {
    await _database?.close();
    _database = null;
  }

  // ─── Inicialización ───────────────────────────────────────────────────────

  Future<Database> _initDB() async {
    // En tests usamos BD en memoria con nombre único para evitar colisiones
    final String path = _inMemory
        ? inMemoryDatabasePath
        : join(await getDatabasesPath(), 'dailymeal_v1.db');

    return await openDatabase(
      path,
      version: 2,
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
        isSynced    INTEGER DEFAULT 0
      )
    ''');

    // Índices para búsquedas rápidas por fecha y tipo
    await db.execute('CREATE INDEX idx_meals_date ON meals(date)');
    await db.execute('CREATE INDEX idx_meals_type ON meals(type)');
  }

  /// Migración segura: si el usuario tenía la BD anterior (pantryV2.db) no pierde datos
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Añadimos los índices si no existen (primera migración)
      try {
        await db.execute('CREATE INDEX IF NOT EXISTS idx_meals_date ON meals(date)');
        await db.execute('CREATE INDEX IF NOT EXISTS idx_meals_type ON meals(type)');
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

  /// Todas las comidas, más reciente primero
  Future<List<Meal>> getMeals() async {
    final db = await database;
    final List<Map<String, dynamic>> maps =
        await db.query('meals', orderBy: 'date DESC');
    return maps.map((m) => Meal.fromMap(m)).toList();
  }

  /// Comidas de un día específico (formato ISO: '2025-03-09')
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

  /// Comidas por tipo (ej: 'Desayuno')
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

  /// Últimas N comidas (para análisis de IA)
  Future<List<Meal>> getRecentMeals({int limit = 10}) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'meals',
      orderBy: 'date DESC',
      limit  : limit,
    );
    return maps.map((m) => Meal.fromMap(m)).toList();
  }

  /// Comidas en rango de fechas — útil para análisis semanal/mensual
  Future<List<Meal>> getMealsByDateRange(
      DateTime from, DateTime to) async {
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

  /// Conteo de comidas por tipo en los últimos N días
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