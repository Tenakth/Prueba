import 'package:sqflite/sqflite.dart';
import '../services/database_service.dart'; // <-- Cambia esta importación
import '../../domain/models/sale.dart';
import '../../domain/models/sale_item.dart';

class SaleRepository {
  final DatabaseService _dbService = DatabaseService();

  // ================== GUARDAR VENTA ==================
  Future<void> saveSale(Sale sale) async {
    final db = await _dbService.database;

    await db.transaction((txn) async {
      // Insertar la venta
      final saleId = await txn.insert('sales', {
        'date': sale.date.toIso8601String(),
        'total': sale.total,
      });

      // Insertar items
      for (final item in sale.items) {
        await txn.insert('sale_items', {
          'sale_id': saleId,
          'product_id': item.productId,
          'product_name': item.productName,
          'quantity': item.quantity,
          'price': item.price,
          'subtotal': item.price * item.quantity,
        });
      }
    });
  }

  // ================== OBTENER TOTAL DE VENTAS HOY ==================
  Future<double> getTodaySalesTotal() async {
    final db = await _dbService.database;

    final today = DateTime.now().toIso8601String().split('T')[0];

    final result = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(total), 0) as total_sales
      FROM sales 
      WHERE date LIKE ?
    ''',
      ['$today%'],
    );

    return result.first['total_sales'] as double? ?? 0.0;
  }
}
