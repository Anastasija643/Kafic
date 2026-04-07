import 'package:flutter/material.dart';
import '../models/table.dart';
import '../services/table_service.dart';


class TableProvider extends ChangeNotifier {
  final TableService _tableService = TableService();
  List<CafeTable> _tables = [];
  bool _isLoading = false;

  TableProvider() {
    loadTables();
  }

  List<CafeTable> get tables => _tables;
  bool get isLoading => _isLoading;

  Future<void> loadTables() async {
    _isLoading = true;
    notifyListeners();

    _tables = _tableService.getAllTables();

    _isLoading = false;
    notifyListeners();
  }

  void occupyTable(int tableId, String waiterId) {
    _tableService.occupyTable(tableId, waiterId);
    loadTables(); // Osvježi listu
  }

  Future<void> releaseTable(int tableId) async {
    _tableService.releaseTable(tableId);
    loadTables(); // Osvježi listu
  }

  Future<void> addTable(CafeTable table) async {
    _tableService.addTable(table);
    await loadTables();
  }

  Future<void> deleteTable(int tableId) async {
    _tableService.deleteTable(tableId);
    await loadTables();
  }

  CafeTable? getTableById(int id) {
    try {
      return _tables.firstWhere((table) => table.id == id);
    } catch (e) {
      return null;
    }
  }
}