import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class DbService {
  static Database? _database;
  static const String dbName = 'app_user_database.db';
  static const String tableName = 'users';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, dbName);

    try {
      return await openDatabase(
        path,
        version: 2,
        onCreate: _createTable,
        onUpgrade: _onUpgrade,
      );
    } catch (e) {
      print('DB_SERVICE FATAL ERROR: Gagal membuka atau membuat database: $e');
      rethrow;
    }
  }

  Future _createTable(Database db, int version) async {
    try {
      await db.execute('''
        CREATE TABLE $tableName (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          username TEXT UNIQUE NOT NULL,
          email TEXT UNIQUE NOT NULL,
          hashed_password TEXT NOT NULL,
          photo_path TEXT
        )
      ''');
    } catch (e) {
      print('DB_SERVICE ERROR: Gagal membuat tabel: $e');
      rethrow;
    }
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute("DROP TABLE IF EXISTS $tableName");
      await _createTable(db, newVersion);
    }
  }

  // ------------------------------
  // REGISTER USER
  // ------------------------------
  Future<int> registerUser(
      String username, String email, String hashedPassword) async {
    final db = await database;
    try {
      return await db.insert(
        tableName,
        {
          'username': username,
          'email': email,
          'hashed_password': hashedPassword,
        },
        conflictAlgorithm: ConflictAlgorithm.fail,
      );
    } catch (e) {
      print("REGISTER ERROR: $e");
      return -1;
    }
  }

  // ------------------------------
  // LOGIN (USERNAME/EMAIL + PASSWORD)
  // ------------------------------
  Future<Map<String, dynamic>?> getUserByCredentials(
      String identifier, String hashedPassword) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      columns: ['id', 'username', 'email', 'hashed_password', 'photo_path'],
      where: '(username = ? OR email = ?) AND hashed_password = ?',
      whereArgs: [identifier, identifier, hashedPassword],
    );
    return maps.isNotEmpty ? maps.first : null;
  }

  // ------------------------------
  // GET USER BY USERNAME
  // ------------------------------
  Future<Map<String, dynamic>?> getUserByUsername(String username) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      columns: ['id', 'username', 'email', 'hashed_password', 'photo_path'],
      where: 'username = ?',
      whereArgs: [username],
    );
    return maps.isNotEmpty ? maps.first : null;
  }

  // ------------------------------
  // UPDATE PROFILE
  // ------------------------------
  Future<int> updateUserProfile({
    required int id,
    required String newUsername,
    required String newEmail,
    required String? newHashedPassword,
    required String? newPhotoPath,
  }) async {
    final db = await database;

    Map<String, dynamic> values = {
      'username': newUsername,
      'email': newEmail,
      'photo_path': newPhotoPath,
    };

    if (newHashedPassword != null) {
      values['hashed_password'] = newHashedPassword;
    }

    return await db.update(
      tableName,
      values,
      where: 'id = ?',
      whereArgs: [id],
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ------------------------------
  // CHECK EXISTING USERNAME / EMAIL
  // ------------------------------
  Future<bool> isUsernameOrEmailExist(String username, String email) async {
    final db = await database;

    final List<Map<String, dynamic>> maps = await db.query(
      tableName,
      columns: ['id'],
      where: 'username = ? OR email = ?',
      whereArgs: [username, email],
    );

    return maps.isNotEmpty;
  }
}
