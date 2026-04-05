import 'package:hive/hive.dart';
import '../models/menu_item.dart';
import 'package:uuid/uuid.dart';

const uuid = Uuid();

class MenuService {
  final Box<MenuItem> _menuBox = Hive.box<MenuItem>('menu_items');

  List<MenuItem> getAllMenuItems() => _menuBox.values.toList();

  List<MenuItem> getMenuByCategory(MenuCategory category) {
    return _menuBox.values.where((item) => item.category == category).toList();
  }

  List<MenuCategory> getAllCategories() {
    return MenuCategory.values;
  }

  Future<void> addMenuItem(MenuItem item) async {
    await _menuBox.put(item.id, item);
  }

  Future<void> updateMenuItem(String id, String newName, double newPrice) async {
    final item = _menuBox.get(id);
    if (item != null) {
      item.name = newName;
      item.price = newPrice;
      await item.save(); // Čekamo da se čuvanje završi
    }
  }

  Future<void> deleteMenuItem(String id) async {
    await _menuBox.delete(id);
  }

  Future<void> toggleAvailability(String id) async {
    final item = _menuBox.get(id);
    if (item != null) {
      item.isAvailable = !item.isAvailable;
      await item.save();
    }
  }
}