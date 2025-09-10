import 'package:app_login/models/user.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';

class DatabaseHelper {
  static Database? _database;
  static const String _databaseName = "user_database.db";
  static const int _databaseVersion = 1;
  static const String _tableName = "users";

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');
  }

  // Inserta un nuevo usuario en la tabla.
  Future<int> insertUser(User user) async {
    try {
      Database db = await instance.database;
      return await db.insert(_tableName, user.toMap());
    } catch (e) {
      print('Error al insertar usuario: $e');
      return -1;
    }
  }

  // Busca un usuario por su correo electrónico.
  Future<User?> getUserByEmail(String email) async {
    try {
      Database db = await instance.database;
      List<Map> results = await db.query(
        _tableName,
        where: 'email = ?',
        whereArgs: [email],
      );
      if (results.isNotEmpty) {
        return User.fromMap(results.first as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error al buscar usuario: $e');
      return null;
    }
  }
}