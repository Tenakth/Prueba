class Product {
  final int? id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String category;
  final String unit;

  Product({
    this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.category,
    required this.unit,
  });

  // ================== COPY WITH ==================
  Product copyWith({
    int? id,
    String? name,
    String? description,
    double? price,
    int? stock,
    String? category,
    String? unit,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      category: category ?? this.category,
      unit: unit ?? this.unit,
    );
  }

  // ================== FROM MAP ==================
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String,
      price: (map['price'] as num).toDouble(),
      stock: map['stock'] as int,
      category: map['category'] as String,
      unit: map['unit'] as String,
    );
  }

  // ================== TO MAP ==================
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'category': category,
      'unit': unit,
    };
  }

  // ================== FROM JSON ==================
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product.fromMap(json);
  }

  // ================== TO JSON ==================
  Map<String, dynamic> toJson() {
    return toMap();
  }
}