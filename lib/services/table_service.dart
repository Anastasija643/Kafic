import 'package:hive/hive.dart';
import '../models/table.dart';
import '../models/order_item.dart';

class TableService {
  final Box<CafeTable> _tableBox = Hive.box<CafeTable>('tables');

  List<CafeTable> getAllTables() => _tableBox.values.toList();

  CafeTable? getTableById(int id) {
    return _tableBox.get(id);
  }

  bool occupyTable(int tableId, String waiterId) {
    final table = _tableBox.get(tableId);
    if (table != null && !table.isOccupied) {
      final updatedTable = table.copyWith(
        isOccupied: true,
        waiterId: waiterId,
        occupiedSince: DateTime.now(),
      );
      _tableBox.put(tableId, updatedTable);
      return true;
    }
    return false;
  }

  bool releaseTable(int tableId) {
    final table = _tableBox.get(tableId);
    if (table != null && table.isOccupied) {
      final updatedTable = table.copyWith(
        isOccupied: false,
        waiterId: null,
        occupiedSince: null,
        orders: [],
        totalAmount: 0.0,
      );
      _tableBox.put(tableId, updatedTable);
      return true;
    }
    return false;
  }

  bool addOrderToTable(int tableId, OrderItem order) {
    final table = _tableBox.get(tableId);
    if (table != null) {
      final updatedOrders = [...table.orders, order];
      final newTotal = updatedOrders.fold(0.0, (sum, item) => sum + item.total);

      final updatedTable = table.copyWith(
        orders: updatedOrders,
        totalAmount: newTotal,
      );
      _tableBox.put(tableId, updatedTable);
      return true;
    }
    return false;
  }

  bool removeOrderItem(int tableId, String orderItemId) {
    final table = _tableBox.get(tableId);
    if (table != null) {
      final updatedOrders = table.orders.where((item) => item.id != orderItemId).toList();
      final newTotal = updatedOrders.fold(0.0, (sum, item) => sum + item.total);

      final updatedTable = table.copyWith(
        orders: updatedOrders,
        totalAmount: newTotal,
      );
      _tableBox.put(tableId, updatedTable);
      return true;
    }
    return false;
  }

  bool updateOrderItemQuantity(int tableId, String orderItemId, int newQuantity) {
    final table = _tableBox.get(tableId);
    if (table != null) {
      final updatedOrders = table.orders.map((item) {
        if (item.id == orderItemId) {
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

      final newTotal = updatedOrders.fold(0.0, (sum, item) => sum + item.total);

      final updatedTable = table.copyWith(
        orders: updatedOrders,
        totalAmount: newTotal,
      );
      _tableBox.put(tableId, updatedTable);
      return true;
    }
    return false;
  }

  void addTable(CafeTable table) {
    _tableBox.put(table.id, table);
  }

  bool deleteTable(int tableId) {
    if (_tableBox.containsKey(tableId)) {
      _tableBox.delete(tableId);
      return true;
    }
    return false;
  }

  bool updateTablePosition(int tableId, int x, int y) {
    final table = _tableBox.get(tableId);
    if (table != null) {
      final updatedTable = table.copyWith(
        positionX: x,
        positionY: y,
      );
      _tableBox.put(tableId, updatedTable);
      return true;
    }
    return false;
  }
}