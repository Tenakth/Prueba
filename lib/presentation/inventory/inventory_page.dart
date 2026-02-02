import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/colors.dart';
import '../../domain/models/product.dart';
import '../../domain/providers/product_provider.dart';
import 'add_product_page.dart';
import 'edit_product_page.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    try {
      // Inicializar el provider
      await context.read<ProductProvider>().initialize();
      setState(() {
        _initialized = true;
      });
    } catch (e) {
      print('Error inicializando: $e');
      // Mostrar error al usuario
    }
  }

  // ... resto del código igual que antes ...

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final products = productProvider.products;

    if (!_initialized || productProvider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (productProvider.error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Inventario')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Error: ${productProvider.error}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _initializeData,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Inventario')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddProductPage()),
          );
          // Recargar después de agregar
          await productProvider.loadProducts();
        },
        child: const Icon(Icons.add),
      ),
      body: _buildBody(productProvider, products),
    );
  }

  Widget _buildBody(ProductProvider provider, List<Product> products) {
    if (products.isEmpty) {
      return const Center(child: Text('No hay productos. Agrega uno nuevo.'));
    }

    return ListView.builder(
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return ListTile(
          title: Text(product.name),
          subtitle: Text('Stock: ${product.stock}'),
          trailing: Text('\$${product.price.toStringAsFixed(2)}'),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EditProductPage(product: product),
              ),
            );
          },
        );
      },
    );
  }
}
