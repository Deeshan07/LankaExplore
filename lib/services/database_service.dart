
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance = DatabaseService._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'lanka_explore.db');

    _database = await openDatabase(
      path,
      version: 3,

      onCreate: (db, version) async {
        await _createTripsTable(db);
        await _createFavoritesTable(db);
        await _createDestinationsTable(db);
      },

      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createFavoritesTable(db);
        }

        if (oldVersion < 3) {
          await _createDestinationsTable(db);
        }
      },
    );

    return _database!;
  }

  // ==================== TABLE CREATION ====================

  Future<void> _createTripsTable(Database db) async {
    await db.execute('''
      CREATE TABLE trips (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        destination TEXT NOT NULL,
        startDate TEXT NOT NULL,
        endDate TEXT NOT NULL,
        budget REAL NOT NULL,
        notes TEXT NOT NULL DEFAULT ''
      )
    ''');
  }

  Future<void> _createFavoritesTable(Database db) async {
    await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        district TEXT NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createDestinationsTable(Database db) async {
    await db.execute('''
      CREATE TABLE destinations (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        district TEXT NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        iconKey TEXT NOT NULL
      )
    ''');
  }

  // ==================== TRIPS CRUD ====================

  Future<int> addTrip(Map<String, dynamic> trip) async {
    final db = await database;

    return db.insert(
      'trips',
      {
        'title': trip['title'],
        'destination': trip['destination'],
        'startDate': trip['startDate'],
        'endDate': trip['endDate'],
        'budget': trip['budget'],
        'notes': trip['notes'] ?? '',
      },
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<Map<String, dynamic>>> getTrips() async {
    final db = await database;

    return db.query(
      'trips',
      orderBy: 'startDate ASC',
    );
  }

  Future<Map<String, dynamic>?> getTripById(int id) async {
    final db = await database;

    final result = await db.query(
      'trips',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return result.first;
  }

  Future<int> updateTrip(int id, Map<String, dynamic> trip) async {
    final db = await database;

    return db.update(
      'trips',
      {
        'title': trip['title'],
        'destination': trip['destination'],
        'startDate': trip['startDate'],
        'endDate': trip['endDate'],
        'budget': trip['budget'],
        'notes': trip['notes'] ?? '',
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteTrip(int id) async {
    final db = await database;

    return db.delete(
      'trips',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> getTripCount() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM trips',
    );

    return result.first['total'] as int;
  }

  // ==================== FAVORITES CRUD ====================

  Future<int> addFavorite(Map<String, dynamic> destination) async {
    final db = await database;

    return db.insert(
      'favorites',
      {
        'name': destination['name'],
        'district': destination['district'],
        'category': destination['category'],
        'description': destination['description'],
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List<Map<String, dynamic>>> getFavorites() async {
    final db = await database;

    return db.query(
      'favorites',
      orderBy: 'name ASC',
    );
  }

  Future<bool> isFavorite(String name) async {
    final db = await database;

    final result = await db.query(
      'favorites',
      columns: ['id'],
      where: 'name = ?',
      whereArgs: [name],
      limit: 1,
    );

    return result.isNotEmpty;
  }

  Future<int> removeFavorite(String name) async {
    final db = await database;

    return db.delete(
      'favorites',
      where: 'name = ?',
      whereArgs: [name],
    );
  }

  Future<int> getFavoriteCount() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM favorites',
    );

    return result.first['total'] as int;
  }

  // ==================== DESTINATIONS OFFLINE CACHE ====================

  // Save online destinations into SQLite.
  Future<void> cacheDestinations(
      List<Map<String, dynamic>> destinations,
      ) async {
    final db = await database;

    final batch = db.batch();

    for (final destination in destinations) {
      batch.insert(
        'destinations',
        {
          'id': destination['id'] ??
              (destination['name'] as String)
                  .toLowerCase()
                  .replaceAll(' ', '_'),
          'name': destination['name'],
          'district': destination['district'],
          'category': destination['category'],
          'description': destination['description'],
          'iconKey': destination['iconKey'] ?? 'place',
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  // Read destinations from SQLite when offline.
  Future<List<Map<String, dynamic>>> getCachedDestinations() async {
    final db = await database;

    return db.query(
      'destinations',
      orderBy: 'name ASC',
    );
  }

  // Check whether offline destination data exists.
  Future<bool> hasCachedDestinations() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM destinations',
    );

    return (result.first['total'] as int) > 0;
  }

  // ==================== DATABASE MANAGEMENT ====================

  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
