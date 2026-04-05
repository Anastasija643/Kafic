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

  // copyWith metoda - ispravljena verzija
  CafeTable copyWith({
    int? id,
    int? number,
    int? positionX,
    int? positionY,
    bool? isOccupied,
    String? waiterId,
    DateTime? occupiedSince,
    List<OrderItem>? orders,
    double? totalAmount,
  }) {
    return CafeTable(
      id: id ?? this.id,
      number: number ?? this.number,
      positionX: positionX ?? this.positionX,
      positionY: positionY ?? this.positionY,
      isOccupied: isOccupied ?? this.isOccupied,
      waiterId: waiterId ?? this.waiterId,
      occupiedSince: occupiedSince ?? this.occupiedSince,
      orders: orders ?? this.orders,
      totalAmount: totalAmount ?? this.totalAmount,
    );
  }

  // Pomoćne getter metode
  int get itemCount => orders.length;

  double get total => orders.fold(0, (sum, item) => sum + item.total);
}