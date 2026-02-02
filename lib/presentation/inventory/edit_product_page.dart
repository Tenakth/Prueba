import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/colors.dart';
import '../../domain/models/product.dart';
import '../../domain/providers/product_provider.dart';

class EditProductPage extends StatefulWidget {
  final Product product;

  const EditProductPage({
    super.key,
    required this.product,
  });

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _price;
  late final TextEditingController _stock;
  late final TextEditingController _category;
  late final TextEditingController _unit;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.product.name);
    _description =
        TextEditingController(text: widget.product.description);
    _price =
        TextEditingController(text: widget.product.price.toString());
    _stock =
        TextEditingController(text: widget.product.stock.toString());
    _category =
        TextEditingController(text: widget.product.category);
    _unit = TextEditingController(text: widget.product.unit);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final updatedProduct = widget.product.copyWith(
      name: _name.text.trim(),
      description: _description.text.trim(),
      price: double.parse(_price.text),
      stock: int.parse(_stock.text),
      category: _category.text.trim(),
      unit: _unit.text.trim(),
    );

    await context
        .read<ProductProvider>()
        .updateProduct(updatedProduct);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Producto actualizado')),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar producto'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _field(_name, 'Nombre', Icons.inventory),
              const SizedBox(height: 12),
              _field(_description, 'Descripción', Icons.description),
              const SizedBox(height: 12),
              _field(
                _price,
                'Precio',
                Icons.attach_money,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              _field(
                _stock,
                'Stock',
                Icons.storage,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              _field(_category, 'Categoría', Icons.category),
              const SizedBox(height: 12),
              _field(_unit, 'Unidad', Icons.straighten),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                onPressed: _save,
                child: const Text('Guardar cambios'),
              ),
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
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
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
