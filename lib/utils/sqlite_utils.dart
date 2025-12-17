import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:io';

class DBHelper {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'vehicle_security.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE vehicles (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            photo_path TEXT,
            entry_time INTEGER,
            exit_time INTEGER,
            vehicle_id TEXT,
            status TEXT DEFAULT 'entered',
            qr_data TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE IF NOT EXISTS photos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            vehicle_id INTEGER,
            photo_type TEXT, -- 'entry' or 'exit'
            photo_path TEXT,
            timestamp INTEGER,
            FOREIGN KEY (vehicle_id) REFERENCES vehicles(id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  // INSERT Vehicle Record
  Future<int> insertVehicle({
    required String photoPath,
    required String vehicleId,
    String? plateNumber,
    required String qrData,
  }) async {
    final db = await database;

    return await db.insert('vehicles', {
      'photo_path': photoPath,
      'entry_time': DateTime.now().millisecondsSinceEpoch,
      'vehicle_id': vehicleId,
      'qr_data': qrData,
      'status': 'entered',
    });
  }

  // GET Vehicle by ID
  Future<Map<String, dynamic>?> getVehicle(int vehicleId) async {
    final db = await database;

    final result = await db.query(
      'vehicles',
      where: 'id = ?',
      whereArgs: [vehicleId],
    );

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  // GET Vehicle by QR Data
  Future<Map<String, dynamic>?> getVehicleByQRData(String qrData) async {
    final db = await database;

    final result = await db.query(
      'vehicles',
      where: 'qr_data = ?',
      whereArgs: [qrData],
    );

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  // UPDATE Vehicle Exit
  Future<int> updateVehicleExit({
    required int vehicleId,
    required String exitPhotoPath,
  }) async {
    final db = await database;

    return await db.update(
      'vehicles',
      {'exit_time': DateTime.now().millisecondsSinceEpoch, 'status': 'exited'},
      where: 'id = ?',
      whereArgs: [vehicleId],
    );
  }

  // GET All Entered Vehicles
  Future<List<Map<String, dynamic>>> getEnteredVehicles() async {
    final db = await database;

    return await db.query(
      'vehicles',
      where: 'status = ?',
      whereArgs: ['entered'],
      orderBy: 'entry_time DESC',
    );
  }

  // GET Vehicle History
  Future<List<Map<String, dynamic>>> getVehicleHistory() async {
    final db = await database;

    return await db.query('vehicles', orderBy: 'entry_time DESC', limit: 50);
  }

  // Add Exit Photo
  Future<int> addExitPhoto({
    required int vehicleId,
    required String photoPath,
  }) async {
    final db = await database;

    return await db.insert('photos', {
      'vehicle_id': vehicleId,
      'photo_type': 'exit',
      'photo_path': photoPath,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  // Get Photos for Vehicle
  Future<List<Map<String, dynamic>>> getVehiclePhotos(int vehicleId) async {
    final db = await database;

    return await db.query(
      'photos',
      where: 'vehicle_id = ?',
      whereArgs: [vehicleId],
      orderBy: 'timestamp DESC',
    );
  }
}
