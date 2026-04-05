import '../models/table.dart';
import '../models/order_item.dart';

class TableService {
  List<CafeTable> _tables = [];

  TableService() {
    _initMockTables();
  }

  void _initMockTables() {
    _tables = List.generate(15, (index) => CafeTable(
      id: index + 1,
      number: index + 1,
      positionX: (index % 5) * 100,
      positionY: (index ~/ 5) * 120,
      isOccupied: false,
      orders: [],
      totalAmount: 0.0,  // ISPRAVLJENO: double umjesto int
    ));
  }

  // Dohvatanje svih stolova
  List<CafeTable> getAllTables() => _tables;

  // Dohvatanje jednog stola po ID
  CafeTable? getTableById(int id) {
    try {
      return _tables.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }

  // Zauzimanje stola
  bool occupyTable(int tableId, String waiterId) {
    final index = _tables.indexWhere((t) => t.id == tableId);
    if (index != -1 && !_tables[index].isOccupied) {
      _tables[index] = _tables[index].copyWith(
        isOccupied: true,
        waiterId: waiterId,
        occupiedSince: DateTime.now(),
      );
      return true;
    }
    return false;
  }

  // Oslobađanje stola (kad se plati račun)
  bool releaseTable(int tableId) {
    final index = _tables.indexWhere((t) => t.id == tableId);
    if (index != -1 && _tables[index].isOccupied) {
      _tables[index] = _tables[index].copyWith(
        isOccupied: false,
        waiterId: null,
        occupiedSince: null,
        orders: [],
        totalAmount: 0.0,  // ISPRAVLJENO: double umjesto int
      );
      return true;
    }
    return false;
  }

  // Dodavanje porudžbine na sto
  bool addOrderToTable(int tableId, OrderItem order) {
    final index = _tables.indexWhere((t) => t.id == tableId);
    if (index != -1) {
      final updatedOrders = [..._tables[index].orders, order];
      // ISPRAVLJENO: 0.0 umjesto 0 (double umjesto int)
      final newTotal = updatedOrders.fold(0.0, (sum, item) => sum + item.total);
      _tables[index] = _tables[index].copyWith(
        orders: updatedOrders,
        totalAmount: newTotal,
      );
      return true;
    }
    return false;
  }

  // Uklanjanje stavke iz porudžbine
  bool removeOrderItem(int tableId, String orderItemId) {
    final index = _tables.indexWhere((t) => t.id == tableId);
    if (index != -1) {
      final updatedOrders = _tables[index].orders
          .where((item) => item.id != orderItemId)
          .toList();
      // ISPRAVLJENO: 0.0 umjesto 0 (double umjesto int)
      final newTotal = updatedOrders.fold(0.0, (sum, item) => sum + item.total);
      _tables[index] = _tables[index].copyWith(
        orders: updatedOrders,
        totalAmount: newTotal,
      );
      return true;
    }
    return false;
  }

  // Ažuriranje količine stavke
  bool updateOrderItemQuantity(int tableId, String orderItemId, int newQuantity) {
    final index = _tables.indexWhere((t) => t.id == tableId);
    if (index != -1) {
      final updatedOrders = _tables[index].orders.map((item) {
        if (item.id == orderItemId) {
          // ISPRAVLJENO: Pravimo novi OrderItem umjesto copyWith
          return OrderItem(
            id: item.id,
            menuItemId: item.menuItemId,
            name: item.name,
            price: item.price,
            quantity: newQuantity,
            note: item.note,
            orderTime: item.orderTime,
          );
        }
        return item;
      }).toList();

      // ISPRAVLJENO: 0.0 umjesto 0 (double umjesto int)
      final newTotal = updatedOrders.fold(0.0, (sum, item) => sum + item.total);
      _tables[index] = _tables[index].copyWith(
        orders: updatedOrders,
        totalAmount: newTotal,
      );
      return true;
    }
    return false;
  }

  // ADMIN FUNKCIJE

  // Dodavanje novog stola
  void addTable(CafeTable table) {
    _tables.add(table);
  }

  // Brisanje stola
  bool deleteTable(int tableId) {
    final index = _tables.indexWhere((t) => t.id == tableId);
    if (index != -1) {
      _tables.removeAt(index);
      return true;
    }
    return false;
  }

  // Ažuriranje pozicije stola (za admin panel)
  bool updateTablePosition(int tableId, int x, int y) {
    final index = _tables.indexWhere((t) => t.id == tableId);
    if (index != -1) {
      _tables[index] = _tables[index].copyWith(
        positionX: x,
        positionY: y,
      );
      return true;
    }
    return false;
  }
}