import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import '../inventory/inventory_page.dart';
import '../sales/sale_page.dart';
import '../../domain/providers/product_provider.dart';
import '../../core/constants/colors.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final products = productProvider.products;
    final isLoading = productProvider.isLoading;
    final error = productProvider.error;

    // Calcular estadísticas reales
    final totalProducts = products.length;
    final lowStockCount = products.where((p) => p.stock <= 3).length;
    // Para ventas de hoy, usarías datos reales del SaleProvider
    final todaySales = '0'; // Esto se actualizará cuando implementes ventas

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tienda Familiar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {},
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt), label: 'Ventas'),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2),
            label: 'Inventario',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Ajustes'),
        ],
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SalePage()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const InventoryPage()),
            );
          }
        },
      ),
      body: kIsWeb
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.warning_amber,
                    size: 64,
                    color: AppColors.warning,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Base de datos no disponible en Web',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Esta aplicación requiere SQLite que solo está disponible en plataformas móviles y de escritorio',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            )
          : isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.danger,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error: $error',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ProductProvider>().loadProducts();
                    },
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Resumen superior con datos REALES
                  Row(
                    children: [
                      _SummaryCard(
                        icon: Icons.inventory_2,
                        title: 'Productos',
                        value: totalProducts.toString(),
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 12),
                      _SummaryCard(
                        icon: Icons.warning_amber,
                        title: 'Stock bajo',
                        value: lowStockCount.toString(),
                        color: AppColors.danger,
                      ),
                      const SizedBox(width: 12),
                      _SummaryCard(
                        icon: Icons.attach_money,
                        title: 'Ventas hoy',
                        value: '\$$todaySales',
                        color: AppColors.warning,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Accesos rápidos
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.3,
                    children: [
                      _MenuCard(
                        icon: Icons.receipt_long,
                        label: 'Ventas',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const SalePage()),
                          );
                        },
                      ),
                      _MenuCard(
                        icon: Icons.inventory,
                        label: 'Inventario',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const InventoryPage(),
                            ),
                          );
                        },
                      ),
                      const _MenuCard(icon: Icons.people, label: 'Clientes'),
                      const _MenuCard(icon: Icons.bar_chart, label: 'Reportes'),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Stock bajo (productos REALES con stock bajo)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        'Productos con stock bajo',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Ver todo',
                        style: TextStyle(color: AppColors.primary),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Mostrar productos con stock bajo REALES
                  if (lowStockCount == 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Column(
                          children: const [
                            Icon(
                              Icons.check_circle,
                              size: 48,
                              color: AppColors.primary,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Todos los productos tienen stock suficiente',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...products
                        .where((product) => product.stock <= 3)
                        .take(3) // Mostrar solo 3
                        .map(
                          (product) => _LowStockItem(
                            name: product.name,
                            units: product.stock,
                          ),
                        ),
                ],
              ),
            ),
    );
  }
}

// ==================== WIDGETS AUXILIARES ====================

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _SummaryCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(title),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _MenuCard({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: AppColors.primary),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _LowStockItem extends StatelessWidget {
  final String name;
  final int units;

  const _LowStockItem({required this.name, required this.units});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.circle, color: AppColors.danger, size: 12),
        title: Text(name),
        trailing: Text('$units unidades'),
      ),
    );
  }
}
