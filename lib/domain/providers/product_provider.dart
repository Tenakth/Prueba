import 'package:flutter/material.dart';
import '../../data/services/database_service.dart'; // <-- Agregar
import '../../data/repositories/product_repository.dart';
import '../models/product.dart';

class ProductProvider extends ChangeNotifier {
  final ProductRepository _repository = ProductRepository();
  List<Product> _products = [];
  bool _isLoading = false;
  String? _error;

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Inicializar explícitamente
  Future<void> initialize() async {
    try {
      // Asegurar que la base de datos esté lista
      await DatabaseService().database;
      await loadProducts();
    } catch (e) {
      _error = 'Error inicializando: $e';
      notifyListeners();
    }
  }

  Future<void> loadProducts() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _products = await _repository.getProducts();
    } catch (e) {
      _error = 'Error al cargar productos: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addProduct(Product product) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _repository.insertProduct(product);
      await loadProducts();
    } catch (e) {
      _error = 'Error al agregar producto: $e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProduct(Product product) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _repository.updateProduct(product);
      await loadProducts();
    } catch (e) {
      _error = 'Error al actualizar producto: $e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> removeProduct(int id) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _repository.deleteProduct(id);
      await loadProducts();
    } catch (e) {
      _error = 'Error al eliminar producto: $e';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> decreaseStock({
    required int productId,
    required int quantity,
  }) async {
    try {
      await _repository.decreaseStock(productId: productId, quantity: quantity);
      await loadProducts();
    } catch (e) {
      _error = 'Error al actualizar stock: $e';
      rethrow;
    }
  }
}
