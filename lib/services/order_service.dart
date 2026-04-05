import '../models/menu_item.dart';
import '../models/order_item.dart';
import 'table_service.dart';
import 'package:uuid/uuid.dart';

const uuid = Uuid();

class OrderService {
  List<OrderItem> _currentOrder = [];
  int? _currentTableId;
  TableService? _tableService;

  OrderService({TableService? tableService}) {
    _tableService = tableService;
  }

  void setTableService(TableService tableService) {
    _tableService = tableService;
  }

  // Postavljanje trenutnog stola
  void setCurrentTable(int tableId) {
    _currentTableId = tableId;
  }

  // Dodavanje u korpu
  void addToOrder(MenuItem item, {String? note}) {
    final existingIndex = _currentOrder.indexWhere((o) => o.menuItemId == item.id);

    if (existingIndex != -1) {
      // Ako već postoji, povećaj količinu
      final updated = OrderItem(
        id: _currentOrder[existingIndex].id,
        menuItemId: _currentOrder[existingIndex].menuItemId,
        name: _currentOrder[existingIndex].name,
        price: _currentOrder[existingIndex].price,
        quantity: _currentOrder[existingIndex].quantity + 1,
        note: _currentOrder[existingIndex].note,
        orderTime: _currentOrder[existingIndex].orderTime,
      );
      _currentOrder[existingIndex] = updated;
    } else {
      // Ako ne postoji, dodaj novi
      _currentOrder.add(OrderItem(
        id: uuid.v4(),
        menuItemId: item.id,
        name: item.name,
        price: item.price,
        quantity: 1,
        note: note,
        orderTime: DateTime.now(),
      ));
    }
  }

  // Uklanjanje iz korpe
  void removeFromOrder(String orderItemId) {
    _currentOrder.removeWhere((item) => item.id == orderItemId);
  }

  // Ažuriranje količine
  void updateQuantity(String orderItemId, int newQuantity) {
    final index = _currentOrder.indexWhere((item) => item.id == orderItemId);
    if (index != -1) {
      if (newQuantity <= 0) {
        _currentOrder.removeAt(index);
      } else {
        _currentOrder[index] = OrderItem(
          id: _currentOrder[index].id,
          menuItemId: _currentOrder[index].menuItemId,
          name: _currentOrder[index].name,
          price: _currentOrder[index].price,
          quantity: newQuantity,
          note: _currentOrder[index].note,
          orderTime: _currentOrder[index].orderTime,
        );
      }
    }
  }

  // Dohvatanje trenutne korpe
  List<OrderItem> getCurrentOrder() => _currentOrder;

  // Ukupna cijena
  double get totalAmount {
    return _currentOrder.fold(0.0, (sum, item) => sum + item.total);
  }

  // Brisanje korpe
  void clearOrder() {
    _currentOrder.clear();
  }

  // Slanje porudžbine (čuva na sto)
  Future<bool> submitOrder() async {
    if (_currentTableId == null || _tableService == null) {
      return false;
    }

    for (var item in _currentOrder) {
      _tableService!.addOrderToTable(_currentTableId!, item);
    }

    clearOrder();
    return true;
  }

  // Generisanje računa
  Future<double> generateBill(int tableId) async {
    final table = _tableService?.getTableById(tableId);
    final total = table?.totalAmount ?? 0.0;
    _tableService?.releaseTable(tableId);
    clearOrder();
    return total;
  }
}