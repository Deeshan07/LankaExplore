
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
      version: 1,
      onCreate: (db, version) async {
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
      },
    );

    return _database!;
  }

  // CREATE: Add a new trip
  Future<int> addTrip(Map<String, dynamic> trip) async {
    final db = await database;

    return await db.insert(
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

  // READ: Get all trips
  Future<List<Map<String, dynamic>>> getTrips() async {
    final db = await database;

    return await db.query(
      'trips',
      orderBy: 'startDate ASC',
    );
  }

  // READ: Get one trip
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

  // UPDATE: Edit an existing trip
  Future<int> updateTrip(
      int id,
      Map<String, dynamic> trip,
      ) async {
    final db = await database;

    return await db.update(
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

  // DELETE: Remove a trip
  Future<int> deleteTrip(int id) async {
    final db = await database;

    return await db.delete(
      'trips',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Get the total number of trips
  Future<int> getTripCount() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM trips',
    );

    return result.first['total'] as int;
  }

  // Close the database when needed
  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
