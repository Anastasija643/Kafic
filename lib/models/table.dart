import 'order_item.dart';

class CafeTable {
  final int id;
  final int number;
  int positionX;
  int positionY;
  bool isOccupied;
  String? waiterId;
  DateTime? occupiedSince;
  List<OrderItem> orders;
  double totalAmount;

  CafeTable({
    required this.id,
    required this.number,
    this.positionX = 0,
    this.positionY = 0,
    this.isOccupied = false,
    this.waiterId,
    this.occupiedSince,
    this.orders = const [],
    this.totalAmount = 0,
  });
}