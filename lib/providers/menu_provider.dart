import 'package:flutter/material.dart';
import '../services/menu_service.dart';
import '../models/menu_item.dart';

class MenuProvider extends ChangeNotifier {
  final MenuService _menuService = MenuService();
  List<MenuItem> _allItems = [];
  List<MenuItem> _filteredItems = [];
  String _searchQuery = '';
  bool _isLoading = false;

  MenuProvider() {
    loadMenu();
  }

  List<MenuItem> get allItems => _allItems;
  List<MenuItem> get filteredItems => _filteredItems;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;

  Future<void> loadMenu() async {
    _isLoading = true;
    notifyListeners();

    _allItems = _menuService.getAllMenuItems();
    _filteredItems = _allItems;

    _isLoading = false;
    notifyListeners();
  }

  List<MenuItem> getItemsByCategory(MenuCategory category) {
    return _menuService.getMenuByCategory(category);
  }

  void searchMenu(String query) {
    _searchQuery = query;
    if (query.isEmpty) {
      _filteredItems = _allItems;
    } else {
      _filteredItems = _allItems.where((item) =>
          item.name.toLowerCase().contains(query.toLowerCase())
      ).toList();
    }
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _filteredItems = _allItems;
    notifyListeners();
  }
  // ADMIN FUNKCIJE - DODAJ OVO U MenuProvider klasu

  // Dodavanje novog proizvoda
  Future<void> addMenuItem(MenuItem item) async {
    _menuService.addMenuItem(item);
    await loadMenu();  // Osvježavamo listu
  }

  // Ažuriranje proizvoda
  Future<void> updateMenuItem(String id, String newName, double newPrice) async {
    _menuService.updateMenuItem(id, newName, newPrice);
    await loadMenu();  // Osvježavamo listu
  }

  // Brisanje proizvoda
  Future<void> deleteMenuItem(String id) async {
    _menuService.deleteMenuItem(id);
    await loadMenu();  // Osvježavamo listu
  }

  // Uključi/isključi dostupnost
  Future<void> toggleAvailability(String id) async {
    _menuService.toggleAvailability(id);
    await loadMenu();  // Osvježavamo listu
  }
}