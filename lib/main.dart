import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import 'models/menu_item.dart';
import 'models/order_item.dart';
import 'models/table.dart';
import 'models/user.dart';

import 'providers/auth_provider.dart';
import 'providers/table_provider.dart';
import 'providers/menu_provider.dart';
import 'providers/order_provider.dart';
import 'screens/login_screen.dart';
import 'screens/waiter/tables_screen.dart';
import 'screens/admin/admin_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // 1. Registracija adaptera
  Hive.registerAdapter(MenuCategoryAdapter());
  Hive.registerAdapter(MenuItemAdapter());
  Hive.registerAdapter(OrderItemAdapter());
  Hive.registerAdapter(CafeTableAdapter());
  Hive.registerAdapter(UserRoleAdapter());
  Hive.registerAdapter(UserAdapter());

  // 2. Otvaranje kutija
  await Hive.openBox<MenuItem>('menu_items');
  await Hive.openBox<CafeTable>('tables');
  await Hive.openBox<User>('users');
  await Hive.openBox<OrderItem>('orders');

  // 3. PUNJENJE BAZE (samo prvo pokretanje)
  await _initDatabase();

  // 4. Pokretanje aplikacije
  runApp(const MyApp());
}

Future<void> _initDatabase() async {
  final userBox = Hive.box<User>('users');
  final menuBox = Hive.box<MenuItem>('menu_items');
  final tableBox = Hive.box<CafeTable>('tables');
  final uuid = const Uuid();

  // --- 1. Korisnici ---
  if (userBox.isEmpty) {
    await userBox.putAll({
      '1': User(id: '1', username: 'admin', password: 'admin123', fullName: 'Administrator', role: UserRole.admin, createdAt: DateTime.now()),
      '2': User(id: '2', username: 'marko', password: '1234', fullName: 'Marko Marković', role: UserRole.waiter, createdAt: DateTime.now()),
      '3': User(id: '3', username: 'jelena', password: '1234', fullName: 'Jelena Jovanović', role: UserRole.waiter, createdAt: DateTime.now()),
    });
  }

  // --- 2. Meni ---
  if (menuBox.isEmpty) {
    final items = [
      MenuItem(id: uuid.v4(), name: 'Espresso', price: 150, category: MenuCategory.coffee),
      MenuItem(id: uuid.v4(), name: 'Cappuccino', price: 180, category: MenuCategory.coffee),
      MenuItem(id: uuid.v4(), name: 'Topla čokolada', price: 200, category: MenuCategory.hotChocolate),
      MenuItem(id: uuid.v4(), name: 'Jelen pivo (0.5l)', price: 250, category: MenuCategory.alcohol),
      MenuItem(id: uuid.v4(), name: 'Coca Cola', price: 150, category: MenuCategory.softDrinks),
      MenuItem(id: uuid.v4(), name: 'Sendvič', price: 300, category: MenuCategory.food),
    ];
    await menuBox.putAll({ for (var item in items) item.id: item });
  }

  // --- 3. Stolovi ---
  if (tableBox.isEmpty) {
    final Map<int, CafeTable> tables = {};
    for (int i = 0; i < 15; i++) {
      tables[i + 1] = CafeTable(
        id: i + 1,
        number: i + 1,
        positionX: (i % 5) * 100,
        positionY: (i ~/ 5) * 120,
        isOccupied: false,
        orders: [],
        totalAmount: 0.0,
      );
    }
    await tableBox.putAll(tables);
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TableProvider()),
        ChangeNotifierProvider(create: (_) => MenuProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
      ],
      child: MaterialApp(
        title: 'Konobar Go',
        theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.light), useMaterial3: true),
        darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark), useMaterial3: true),
        home: const LoginScreen(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/tables': (context) => const TablesScreen(),
          '/admin': (context) => const AdminDashboard(),
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}