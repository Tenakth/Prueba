import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    // Inicializar explícitamente
    await _initialize();
    return _database!;
  }

  Future<void> _initialize() async {
    try {
      // No inicializar base de datos en web
      if (kIsWeb) {
        print('⚠️  Base de datos no soportada en web');
        throw Exception('Base de datos SQLite no soportada en web');
      }

      // Inicializar sqflite para plataformas móviles y de escritorio
      await _initSqflite();

      // Configurar la base de datos
      final databasesPath = await getDatabasesPath();
      final path = join(databasesPath, 'tienda_familiar.db');

      _database = await openDatabase(
        path,
        version: 1,
        onCreate: _createDatabase,
        onConfigure: _configureDatabase,
      );

      print('✅ Base de datos inicializada correctamente en: $path');
    } catch (e) {
      print('❌ Error inicializando base de datos: $e');
      rethrow;
    }
  }

  Future<void> _initSqflite() async {
    // Esto asegura que sqflite esté inicializado
    await getDatabasesPath();
  }

  Future<void> _configureDatabase(Database db) async {
    // Activar claves foráneas
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _createDatabase(Database db, int version) async {
    // Tabla de productos
    await db.execute('''
      CREATE TABLE IF NOT EXISTS products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        price REAL NOT NULL,
        stock INTEGER NOT NULL DEFAULT 0,
        category TEXT,
        unit TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Tabla de ventas
    await db.execute('''
      CREATE TABLE IF NOT EXISTS sales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        total REAL NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Tabla de items de venta
    await db.execute('''
      CREATE TABLE IF NOT EXISTS sale_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sale_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        product_name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        price REAL NOT NULL,
        subtotal REAL NOT NULL,
        FOREIGN KEY (sale_id) REFERENCES sales (id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES products (id)
      )
    ''');

    print('✅ Tablas creadas correctamente');
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
      print('✅ Base de datos cerrada');
    }
  }

  // Método para debug: ver todas las tablas
  Future<List<Map<String, dynamic>>> getTableInfo() async {
    final db = await database;
    return await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name",
    );
  }
}
