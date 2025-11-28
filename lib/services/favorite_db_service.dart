import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/favorite_model.dart';

class FavoriteDbService {
  static Database? _database;
  static const String tableName = 'favorites';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'favorite_articles.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        return db.execute(
          '''
          CREATE TABLE $tableName(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            apiId INTEGER,
            title TEXT,
            newsSite TEXT,
            publishedAt TEXT,
            apiUrl TEXT,
            menuType TEXT,
            UNIQUE(apiId, menuType) ON CONFLICT IGNORE
          )
          ''',
        );
      },
    );
  }

  Future<int> insertFavorite(FavoriteItem item) async {
    final db = await database;
    // Cek apakah item sudah ada sebelum insert
    if (await isFavorite(item.apiId, item.menuType)) {
      return 0; // Sudah ada, tidak di-insert
    }
    return await db.insert(tableName, item.toMap());
  }

  Future<int> deleteFavorite(int id) async {
    final db = await database;
    return await db.delete(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete berdasarkan API ID dan Menu Type (untuk Detail Screen)
  Future<int> deleteFavoriteByApiId(int apiId, String menuType) async {
    final db = await database;
    return await db.delete(
      tableName,
      where: 'apiId = ? AND menuType = ?',
      whereArgs: [apiId, menuType],
    );
  }

  Future<List<FavoriteItem>> getFavorites() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(tableName);
    return List.generate(maps.length, (i) {
      return FavoriteItem.fromMap(maps[i]);
    });
  }
  
  Future<bool> isFavorite(int apiId, String menuType) async {
    final db = await database;
    final count = Sqflite.firstIntValue(await db.query(
      tableName,
      columns: ['COUNT(*)'],
      where: 'apiId = ? AND menuType = ?',
      whereArgs: [apiId, menuType],
    ));
    return count! > 0;
  }
}