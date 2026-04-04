class OrderItem {
  final String id;
  final String menuItemId;
  final String name;
  final double price;
  int quantity;
  String? note;
  final DateTime orderTime;

  OrderItem({
    required this.id,
    required this.menuItemId,
    required this.name,
    required this.price,
    this.quantity = 1,
    this.note,
    required this.orderTime,
  });

  double get total => price * quantity;
}