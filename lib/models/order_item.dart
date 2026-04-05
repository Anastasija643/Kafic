import 'package:hive/hive.dart';

part 'order_item.g.dart';

@HiveType(typeId: 2)
class OrderItem extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String menuItemId;
  @HiveField(2)
  final String name;
  @HiveField(3)
  final double price;
  @HiveField(4)
  int quantity;
  @HiveField(5)
  String? note;
  @HiveField(6)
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