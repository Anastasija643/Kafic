import '../models/menu_item.dart';
import 'package:uuid/uuid.dart';

const uuid = Uuid();

class MenuService {
  List<MenuItem> _menuItems = [];

  MenuService() {
    _initMockMenu();
  }

  void _initMockMenu() {
    _menuItems = [
      // KAFE
      MenuItem(id: uuid.v4(), name: 'Espresso', price: 150, category: MenuCategory.coffee),
      MenuItem(id: uuid.v4(), name: 'Cappuccino', price: 180, category: MenuCategory.coffee),
      MenuItem(id: uuid.v4(), name: 'Latte', price: 190, category: MenuCategory.coffee),
      MenuItem(id: uuid.v4(), name: 'Makijato', price: 170, category: MenuCategory.coffee),
      MenuItem(id: uuid.v4(), name: 'Nescaffe', price: 160, category: MenuCategory.coffee),

      // TOPLI NAPICI
      MenuItem(id: uuid.v4(), name: 'Topla čokolada', price: 200, category: MenuCategory.hotChocolate),
      MenuItem(id: uuid.v4(), name: 'Čaj (kamilica)', price: 150, category: MenuCategory.tea),
      MenuItem(id: uuid.v4(), name: 'Čaj (nana)', price: 150, category: MenuCategory.tea),

      // HLADNI NAPICI
      MenuItem(id: uuid.v4(), name: 'Frape (čokolada)', price: 250, category: MenuCategory.coldDrinks),
      MenuItem(id: uuid.v4(), name: 'Frape (vanila)', price: 250, category: MenuCategory.coldDrinks),
      MenuItem(id: uuid.v4(), name: 'Ledena kafa', price: 230, category: MenuCategory.coldDrinks),

      // ALKOHOL
      MenuItem(id: uuid.v4(), name: 'Jelen pivo (0.5l)', price: 250, category: MenuCategory.alcohol),
      MenuItem(id: uuid.v4(), name: 'Nikšićko pivo (0.5l)', price: 240, category: MenuCategory.alcohol),
      MenuItem(id: uuid.v4(), name: 'Rakija (0.03l)', price: 180, category: MenuCategory.alcohol),
      MenuItem(id: uuid.v4(), name: 'Vinjak (0.03l)', price: 200, category: MenuCategory.alcohol),
      MenuItem(id: uuid.v4(), name: 'Pelinkovac', price: 170, category: MenuCategory.alcohol),

      // BEZALKOHOLNA PIĆA
      MenuItem(id: uuid.v4(), name: 'Coca Cola', price: 150, category: MenuCategory.softDrinks),
      MenuItem(id: uuid.v4(), name: 'Fanta', price: 150, category: MenuCategory.softDrinks),
      MenuItem(id: uuid.v4(), name: 'Sprite', price: 150, category: MenuCategory.softDrinks),
      MenuItem(id: uuid.v4(), name: 'Schweppes (biter)', price: 160, category: MenuCategory.softDrinks),
      MenuItem(id: uuid.v4(), name: 'Sok (jabuka)', price: 140, category: MenuCategory.softDrinks),
      MenuItem(id: uuid.v4(), name: 'Voda (0.25l)', price: 100, category: MenuCategory.softDrinks),

      // HRANA
      MenuItem(id: uuid.v4(), name: 'Sendvič (kokoška)', price: 300, category: MenuCategory.food),
      MenuItem(id: uuid.v4(), name: 'Sendvič (sunka)', price: 280, category: MenuCategory.food),
      MenuItem(id: uuid.v4(), name: 'Tost (sunka/sir)', price: 250, category: MenuCategory.food),
      MenuItem(id: uuid.v4(), name: 'Tost (kulen)', price: 280, category: MenuCategory.food),
      MenuItem(id: uuid.v4(), name: 'Palačinke (nutela)', price: 320, category: MenuCategory.food),
      MenuItem(id: uuid.v4(), name: 'Palačinke (džem)', price: 300, category: MenuCategory.food),
      MenuItem(id: uuid.v4(), name: 'Kroasan', price: 180, category: MenuCategory.food),

      // SLATKIŠI
      MenuItem(id: uuid.v4(), name: 'Kolač (čokolada)', price: 200, category: MenuCategory.desserts),
      MenuItem(id: uuid.v4(), name: 'Kolač (voćni)', price: 200, category: MenuCategory.desserts),
      MenuItem(id: uuid.v4(), name: 'Tufahije', price: 250, category: MenuCategory.desserts),
    ];
  }

  // Dohvati sve proizvode
  List<MenuItem> getAllMenuItems() => _menuItems;

  // Dohvati proizvode po kategoriji
  List<MenuItem> getMenuByCategory(MenuCategory category) {
    return _menuItems.where((item) => item.category == category).toList();
  }

  // Dohvati sve kategorije
  List<MenuCategory> getAllCategories() {
    return MenuCategory.values;
  }

  // ADMIN FUNKCIJE:
  void addMenuItem(MenuItem item) {
    _menuItems.add(item);
  }

  void updateMenuItem(String id, String newName, double newPrice) {
    final index = _menuItems.indexWhere((item) => item.id == id);
    if (index != -1) {
      _menuItems[index].name = newName;
      _menuItems[index].price = newPrice;
    }
  }

  void deleteMenuItem(String id) {
    _menuItems.removeWhere((item) => item.id == id);
  }

  void toggleAvailability(String id) {
    final index = _menuItems.indexWhere((item) => item.id == id);
    if (index != -1) {
      _menuItems[index].isAvailable = !_menuItems[index].isAvailable;
    }
  }
}