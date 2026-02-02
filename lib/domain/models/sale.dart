import 'sale_item.dart';

class Sale {
  final int? id;
  final DateTime date;
  final double total;
  final List<SaleItem> items;

  Sale({
    this.id,
    required this.date,
    required this.total,
    required this.items,
  });
}
