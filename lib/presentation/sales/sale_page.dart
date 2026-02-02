import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/colors.dart';
import '../../../domain/providers/product_provider.dart';
import '../../../domain/providers/sale_provider.dart';

class SalePage extends StatefulWidget {
  const SalePage({super.key});

  @override
  State<SalePage> createState() => _SalePageState();
}

class _SalePageState extends State<SalePage> {
  @override
  void initState() {
    super.initState();
    // Cargar productos al iniciar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>().products;
    final saleProvider = context.watch<SaleProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva venta'),
        actions: [
          if (saleProvider.items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: () => _clearCart(saleProvider),
              tooltip: 'Vaciar carrito',
            ),
        ],
      ),
      body: Column(
        children: [
          // ================== LISTA DE PRODUCTOS ==================
          Expanded(
            child: products.isEmpty
                ? const Center(
                    child: Text('No hay productos disponibles'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      final isOutOfStock = product.stock <= 0;
                      final alreadyInCart = saleProvider.items
                          .any((item) => item.productId == product.id);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(product.name),
                          subtitle: Text(
                            'Stock: ${product.stock} ${product.unit} • Precio: \$${product.price.toStringAsFixed(2)}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (alreadyInCart)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${saleProvider.items.firstWhere((item) => item.productId == product.id).quantity} en carrito',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.blue,
                                    ),
                                  ),
                                ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: Icon(
                                  isOutOfStock
                                      ? Icons.block
                                      : Icons.add_shopping_cart,
                                  color: isOutOfStock
                                      ? Colors.grey
                                      : AppColors.primary,
                                ),
                                onPressed: isOutOfStock
                                    ? null
                                    : () {
                                        saleProvider.addItem(
                                          productId: product.id!,
                                          productName: product.name,
                                          price: product.price,
                                        );
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                                '${product.name} agregado al carrito'),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                      },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // ================== CARRITO ==================
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: const Border(
                top: BorderSide(color: Colors.grey, width: 0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Carrito de venta',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                if (saleProvider.items.isEmpty)
                  const Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          size: 60,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Agrega productos al carrito',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),

                ...saleProvider.items.map(
                  (item) => Card(
                    margin: const EdgeInsets.only(bottom: 4),
                    child: ListTile(
                      dense: true,
                      title: Text(item.productName),
                      subtitle: Text(
                        '${item.quantity} x \$${item.price.toStringAsFixed(2)} = \$${(item.price * item.quantity).toStringAsFixed(2)}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove),
                            iconSize: 20,
                            onPressed: () {
                              if (item.quantity > 1) {
                                // Si hay más de 1, reducir cantidad
                                saleProvider.addItem(
                                  productId: item.productId,
                                  productName: item.productName,
                                  price: item.price,
                                  quantity: -1,
                                );
                              } else {
                                // Si solo hay 1, eliminar del carrito
                                saleProvider.removeItem(item.productId);
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            iconSize: 20,
                            color: AppColors.danger,
                            onPressed: () {
                              saleProvider.removeItem(item.productId);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                if (saleProvider.items.isNotEmpty) ...[
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total a pagar:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '\$${saleProvider.total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: saleProvider.isEmpty
                              ? null
                              : () => _clearCart(saleProvider),
                          child: const Text('Cancelar'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding:
                                const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: saleProvider.isEmpty
                              ? null
                              : () => _confirmSale(context, saleProvider),
                          child: const Text(
                            'Confirmar venta',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _clearCart(SaleProvider saleProvider) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Vaciar carrito'),
        content: const Text(
          '¿Seguro que deseas vaciar el carrito?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.danger,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Vaciar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      saleProvider.clearCart();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Carrito vaciado'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  Future<void> _confirmSale(BuildContext context, SaleProvider saleProvider) async {
    try {
      await saleProvider.confirmSale(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Venta registrada correctamente'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

      // Recargar productos para actualizar stock
      await context.read<ProductProvider>().loadProducts();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error al registrar venta: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}