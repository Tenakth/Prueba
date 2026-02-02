import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/sale.dart';
import '../models/sale_item.dart';
import '../../data/repositories/sale_repository.dart';
import 'product_provider.dart';

class SaleProvider extends ChangeNotifier {
  final SaleRepository _repository = SaleRepository();
  final List<SaleItem> _items = [];

  // ================== GETTERS ==================
  List<SaleItem> get items => List.unmodifiable(_items);
  bool get isEmpty => _items.isEmpty;

  double get total {
    return _items.fold(
      0.0,
      (sum, item) => sum + (item.price * item.quantity),
    );
  }

  // ================== CARRITO ==================
  void addItem({
    required int productId,
    required String productName,
    required double price,
    int quantity = 1,
  }) {
    final index = _items.indexWhere((item) => item.productId == productId);

    if (index >= 0) {
      final current = _items[index];
      final newQuantity = current.quantity + quantity;

      if (newQuantity <= 0) {
        // Si la cantidad es 0 o negativa, eliminar del carrito
        _items.removeAt(index);
      } else {
        _items[index] = SaleItem(
          productId: current.productId,
          productName: current.productName,
          price: current.price,
          quantity: newQuantity,
        );
      }
    } else if (quantity > 0) {
      _items.add(
        SaleItem(
          productId: productId,
          productName: productName,
          price: price,
          quantity: quantity,
        ),
      );
    }

    notifyListeners();
  }

  void removeItem(int productId) {
    _items.removeWhere((item) => item.productId == productId);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  // ================== CONFIRMAR VENTA ==================
  Future<void> confirmSale(BuildContext context) async {
    if (_items.isEmpty) return;

    final sale = Sale(
      date: DateTime.now(),
      total: total,
      items: List.from(_items),
    );

    try {
      // Guardar la venta
      await _repository.saveSale(sale);

      // Descontar stock de cada producto
      final productProvider = Provider.of<ProductProvider>(context, listen: false);
      
      for (final item in _items) {
        await productProvider.decreaseStock(
          productId: item.productId,
          quantity: item.quantity,
        );
      }

      // Limpiar el carrito
      clearCart();
    } catch (e) {
      rethrow; // Propagar el error
    }
  }

  // ================== OBTENER CANTIDAD DE UN PRODUCTO ==================
  int getItemQuantity(int productId) {
    final item = _items.firstWhere(
      (item) => item.productId == productId,
      orElse: () => SaleItem(
        productId: -1,
        productName: '',
        price: 0,
        quantity: 0,
      ),
    );
    return item.quantity;
  }
}