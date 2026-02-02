import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/colors.dart';
import '../../domain/models/product.dart';
import '../../domain/providers/product_provider.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _categoryController = TextEditingController();
  final _unitController = TextEditingController(text: 'pieza');

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _categoryController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final product = Product(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.parse(_priceController.text),
        stock: int.parse(_stockController.text),
        category: _categoryController.text.trim(),
        unit: _unitController.text.trim(),
      );

      await context.read<ProductProvider>().addProduct(product);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Producto agregado correctamente'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error al guardar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agregar producto'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _field(
                _nameController,
                'Nombre del producto',
                Icons.inventory,
                validator: (v) => v!.isEmpty ? 'Campo obligatorio' : null,
              ),
              const SizedBox(height: 12),
              _field(
                _descriptionController,
                'Descripción',
                Icons.description,
                validator: (v) => null,
              ),
              const SizedBox(height: 12),
              _field(
                _priceController,
                'Precio',
                Icons.attach_money,
                keyboardType: TextInputType.number,
                validator: (v) => double.tryParse(v!) == null || double.parse(v) <= 0
                    ? 'Precio inválido'
                    : null,
              ),
              const SizedBox(height: 12),
              _field(
                _stockController,
                'Stock inicial',
                Icons.storage,
                keyboardType: TextInputType.number,
                validator: (v) => int.tryParse(v!) == null || int.parse(v) < 0
                    ? 'Cantidad inválida'
                    : null,
              ),
              const SizedBox(height: 12),
              _field(
                _categoryController,
                'Categoría (ej. Alimentos, Bebidas)',
                Icons.category,
                validator: (v) => null,
              ),
              const SizedBox(height: 12),
              _field(
                _unitController,
                'Unidad (ej. pieza, kg, litro)',
                Icons.straighten,
                validator: (v) => null,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: _saveProduct,
                  child: const Text('Guardar producto'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}