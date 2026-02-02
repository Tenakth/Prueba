import 'package:sqflite/sqflite.dart';
import '../services/database_service.dart'; // <-- Cambia esta importación
import '../../domain/models/product.dart';

class ProductRepository {
  final DatabaseService _dbService = DatabaseService();

  // ================== INSERTAR PRODUCTO ==================
  Future<int> insertProduct(Product product) async {
    final db = await _dbService.database;

    return await db.insert(
      'products',
      product.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ================== OBTENER TODOS LOS PRODUCTOS ==================
  Future<List<Product>> getProducts() async {
    final db = await _dbService.database;

    final result = await db.query('products', orderBy: 'name ASC');

    return result.map((e) => Product.fromMap(e)).toList();
  }

  // ================== ACTUALIZAR PRODUCTO ==================
  Future<int> updateProduct(Product product) async {
    final db = await _dbService.database;

    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  // ================== ELIMINAR PRODUCTO ==================
  Future<int> deleteProduct(int id) async {
    final db = await _dbService.database;

    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  // ================== DESCONTAR STOCK ==================
  Future<int> decreaseStock({
    required int productId,
    required int quantity,
  }) async {
    final db = await _dbService.database;

    return await db.rawUpdate(
      '''
      UPDATE products 
      SET stock = stock - ?
      WHERE id = ? AND stock >= ?
      ''',
      [quantity, productId, quantity],
    );
  }

  // ================== AUMENTAR STOCK ==================
  Future<int> increaseStock({
    required int productId,
    required int quantity,
  }) async {
    final db = await _dbService.database;

    return await db.rawUpdate(
      '''
      UPDATE products 
      SET stock = stock + ?
      WHERE id = ?
      ''',
      [quantity, productId],
    );
  }

  // ================== OBTENER PRODUCTO POR ID ==================
  Future<Product?> getProductById(int id) async {
    final db = await _dbService.database;

    final result = await db.query('products', where: 'id = ?', whereArgs: [id]);

    if (result.isEmpty) return null;
    return Product.fromMap(result.first);
  }

  // ================== OBTENER PRODUCTOS CON STOCK BAJO ==================
  Future<List<Product>> getLowStockProducts({int threshold = 3}) async {
    final db = await _dbService.database;

    final result = await db.query(
      'products',
      where: 'stock <= ? AND stock > 0',
      whereArgs: [threshold],
      orderBy: 'stock ASC',
    );

    return result.map((e) => Product.fromMap(e)).toList();
  }
}
