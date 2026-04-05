import 'package:flutter/material.dart';
import '../services/order_service.dart';
import '../services/table_service.dart';
import '../models/menu_item.dart';
import '../models/order_item.dart';

class OrderProvider extends ChangeNotifier {
  final OrderService _orderService = OrderService();
  List<OrderItem> _currentOrder = [];
  int? _currentTableId;
  bool _isLoading = false;

  OrderProvider() {
    _orderService.setTableService(TableService());
  }

  List<OrderItem> get currentOrder => _currentOrder;
  double get totalAmount => _orderService.totalAmount;
  bool get isLoading => _isLoading;
  int? get currentTableId => _currentTableId;
  int get itemCount => _currentOrder.length;

  void setCurrentTable(int tableId) {
    _currentTableId = tableId;
    _orderService.setCurrentTable(tableId);
    _currentOrder = _orderService.getCurrentOrder();
    notifyListeners();
  }

  void addToOrder(MenuItem item, {String? note}) {
    _orderService.addToOrder(item, note: note);
    _currentOrder = _orderService.getCurrentOrder();
    notifyListeners();
  }

  void removeFromOrder(String orderItemId) {
    _orderService.removeFromOrder(orderItemId);
    _currentOrder = _orderService.getCurrentOrder();
    notifyListeners();
  }

  void updateQuantity(String orderItemId, int quantity) {
    _orderService.updateQuantity(orderItemId, quantity);
    _currentOrder = _orderService.getCurrentOrder();
    notifyListeners();
  }

  Future<bool> submitOrder() async {
    _isLoading = true;
    notifyListeners();

    final success = await _orderService.submitOrder();

    if (success) {
      _currentOrder = _orderService.getCurrentOrder();
    }

    _isLoading = false;
    notifyListeners();
    return success;
  }

  Future<double> generateBill(int tableId) async {
    _isLoading = true;
    notifyListeners();

    final total = await _orderService.generateBill(tableId);

    _currentOrder = [];
    _currentTableId = null;

    _isLoading = false;
    notifyListeners();
    return total;
  }

  void clearOrder() {
    _orderService.clearOrder();
    _currentOrder = [];
    notifyListeners();
  }
}