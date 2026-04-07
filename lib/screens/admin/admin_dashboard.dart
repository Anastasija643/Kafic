import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/menu_provider.dart';
import '../../providers/table_provider.dart';
import '../../models/menu_item.dart';
import '../../models/table.dart';
import 'package:uuid/uuid.dart';

const uuid = Uuid();

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                authProvider.currentUser?.fullName ?? 'Admin',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              authProvider.logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '📋 Meni', icon: Icon(Icons.restaurant_menu)),
            Tab(text: '🪑 Stolovi', icon: Icon(Icons.table_restaurant)),
            Tab(text: '📊 Statistika', icon: Icon(Icons.bar_chart)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          MenuManagementTab(),
          TablesManagementTab(),
          StatisticsTab(),
        ],
      ),
    );
  }
}

// ==================== TAB 1: UPRAVLJANJE MENIJEM ====================

class MenuManagementTab extends StatefulWidget {
  const MenuManagementTab({super.key});

  @override
  State<MenuManagementTab> createState() => _MenuManagementTabState();
}

class _MenuManagementTabState extends State<MenuManagementTab> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  MenuCategory _selectedCategory = MenuCategory.coffee;
  String? _editingId;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _resetForm() {
    _nameController.clear();
    _priceController.clear();
    _selectedCategory = MenuCategory.coffee;
    _editingId = null;
  }

  void _addOrUpdateItem(MenuProvider provider) {
    if (_nameController.text.isEmpty || _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Popunite sva polja')),
      );
      return;
    }

    final price = double.tryParse(_priceController.text);
    if (price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Neispravna cijena')),
      );
      return;
    }

    if (_editingId == null) {
      final newItem = MenuItem(
        id: uuid.v4(),
        name: _nameController.text,
        price: price,
        category: _selectedCategory,
        isAvailable: true,
      );
      provider.addMenuItem(newItem);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${newItem.name} dodan u meni')),
      );
    } else {
      provider.updateMenuItem(_editingId!, _nameController.text, price);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${_nameController.text} ažuriran')),
      );
    }
    _resetForm();
  }

  void _editItem(MenuItem item) {
    setState(() {
      _editingId = item.id;
      _nameController.text = item.name;
      _priceController.text = item.price.toString();
      _selectedCategory = item.category;
    });
  }

  void _deleteItem(MenuProvider provider, MenuItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Brisanje proizvoda'),
        content: Text('Da li ste sigurni da želite obrisati "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Odustani'),
          ),
          TextButton(
            onPressed: () {
              provider.deleteMenuItem(item.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${item.name} obrisan')),
              );
            },
            child: const Text('Obriši', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menuProvider = Provider.of<MenuProvider>(context);

    return Column(
      children: [
        // Forma za dodavanje/uređivanje
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text(
                _editingId == null ? 'Dodaj novi proizvod' : 'Uredi proizvod',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Naziv proizvoda',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _priceController,
                decoration: const InputDecoration(
                  labelText: 'Cijena (RSD)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<MenuCategory>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Kategorija',
                  border: OutlineInputBorder(),
                ),
                items: MenuCategory.values.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category.displayName),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedCategory = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _addOrUpdateItem(menuProvider),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(_editingId == null ? 'Dodaj' : 'Ažuriraj'),
                    ),
                  ),
                  if (_editingId != null) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _resetForm,
                        child: const Text('Odustani'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        // Lista proizvoda
        Expanded(
          child: menuProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: menuProvider.allItems.length,
            itemBuilder: (context, index) {
              final item = menuProvider.allItems[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: Icon(item.category.icon, size: 30),
                  title: Text(item.name),
                  subtitle: Text('${item.price.toStringAsFixed(2)} RSD'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _editItem(item),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteItem(menuProvider, item),
                      ),
                      Switch(
                        value: item.isAvailable,
                        onChanged: (_) {
                          menuProvider.toggleAvailability(item.id);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ==================== TAB 2: UPRAVLJANJE STOLOVIMA ====================

class TablesManagementTab extends StatefulWidget {
  const TablesManagementTab({super.key});

  @override
  State<TablesManagementTab> createState() => _TablesManagementTabState();
}

class _TablesManagementTabState extends State<TablesManagementTab> {
  final TextEditingController _tableNumberController = TextEditingController();

  void _addTable(TableProvider provider) {
    if (_tableNumberController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unesite broj stola')),
      );
      return;
    }

    final number = int.tryParse(_tableNumberController.text);
    if (number == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Neispravan broj stola')),
      );
      return;
    }

    final exists = provider.tables.any((t) => t.number == number);
    if (exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sto broj $number već postoji')),
      );
      return;
    }

    // Kreiramo novi sto i šaljemo ga provideru
    final noviSto = CafeTable(
      id: number, // Za ID koristimo sam broj stola kako ne bi bilo duplikata
      number: number,
      isOccupied: false,
      orders: [],
      totalAmount: 0.0,
    );
    provider.addTable(noviSto);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sto $number dodat')),
    );
    _tableNumberController.clear();
  }

  void _deleteTable(TableProvider provider, CafeTable table) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Brisanje stola'),
        content: Text('Da li ste sigurni da želite obrisati sto ${table.number}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Odustani'),
          ),
          TextButton(
            onPressed: () {
              // Pozivamo brisanje iz providera
              provider.deleteTable(table.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Sto ${table.number} obrisan')),
              );
            },
            child: const Text('Obriši', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tableProvider = Provider.of<TableProvider>(context);

    return Column(
      children: [
        // Forma za dodavanje stola
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _tableNumberController,
                  decoration: const InputDecoration(
                    labelText: 'Broj stola',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () => _addTable(tableProvider),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Dodaj sto'),
              ),
            ],
          ),
        ),
        // Grid stolova
        Expanded(
          child: tableProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 1,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: tableProvider.tables.length,
            itemBuilder: (context, index) {
              final table = tableProvider.tables[index];
              return SimpleTableCard(
                table: table,
                onDelete: () => _deleteTable(tableProvider, table),
              );
            },
          ),
        ),
      ],
    );
  }
}

// Jednostavna kartica za sto (bez drag and drop)
class SimpleTableCard extends StatelessWidget {
  final CafeTable table;
  final VoidCallback onDelete;

  const SimpleTableCard({
    super.key,
    required this.table,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      color: table.isOccupied ? Colors.red.shade100 : Colors.green.shade100,
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.table_restaurant,
                  size: 40,
                  color: table.isOccupied ? Colors.red.shade700 : Colors.green.shade700,
                ),
                const SizedBox(height: 8),
                Text(
                  'Sto ${table.number}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (table.isOccupied)
                  Text(
                    'Zauzet',
                    style: TextStyle(fontSize: 12, color: Colors.red.shade700),
                  ),
              ],
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: IconButton(
              icon: const Icon(Icons.delete, size: 20, color: Colors.red),
              onPressed: onDelete,
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== TAB 3: STATISTIKA ====================

class StatisticsTab extends StatelessWidget {
  const StatisticsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final tableProvider = Provider.of<TableProvider>(context);

    final ukupnoStolova = tableProvider.tables.length;
    final slobodniStolovi = tableProvider.tables.where((t) => !t.isOccupied).length;
    final zauzetiStolovi = tableProvider.tables.where((t) => t.isOccupied).length;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text(
              'Statistika kafića',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),

            // Kartice sa statistikom
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'Ukupno stolova',
                    value: ukupnoStolova.toString(),
                    icon: Icons.table_restaurant,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _StatCard(
                    title: 'Slobodni stolovi',
                    value: slobodniStolovi.toString(),
                    icon: Icons.check_circle,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _StatCard(
                    title: 'Zauzeti stolovi',
                    value: zauzetiStolovi.toString(),
                    icon: Icons.table_restaurant,
                    color: Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // Procenat popunjenosti
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      'Popunjenost kafića',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    LinearProgressIndicator(
                      value: ukupnoStolova > 0 ? zauzetiStolovi / ukupnoStolova : 0,
                      backgroundColor: Colors.grey.shade300,
                      color: Colors.deepPurple,
                      minHeight: 20,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${ukupnoStolova > 0 ? ((zauzetiStolovi / ukupnoStolova) * 100).toStringAsFixed(1) : 0}% popunjeno',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Informacija o meniju
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      'Meni',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    _buildMenuStats(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuStats(BuildContext context) {
    final menuProvider = Provider.of<MenuProvider>(context);

    final items = menuProvider.allItems;
    final ukupnoProizvoda = items.length;
    final dostupniProizvodi = items.where((i) => i.isAvailable).length;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _StatCard(
              title: 'Ukupno proizvoda',
              value: ukupnoProizvoda.toString(),
              icon: Icons.restaurant_menu,
              color: Colors.orange,
              small: true,
            ),
            _StatCard(
              title: 'Dostupno',
              value: dostupniProizvodi.toString(),
              icon: Icons.check_circle,
              color: Colors.green,
              small: true,
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Lista po kategorijama
        ...MenuCategory.values.map((category) {
          final count = items.where((i) => i.category == category).length;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Icon(category.icon, size: 20),
                const SizedBox(width: 12),
                SizedBox(width: 100, child: Text(category.displayName)),
                const Spacer(),
                Text('$count proizvoda'),
              ],
            ),
          );
        }),
      ],
    );
  }
}

// Widget za statističku karticu
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final bool small;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: EdgeInsets.all(small ? 12 : 16),
        child: Column(
          children: [
            Icon(icon, size: small ? 30 : 40, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: small ? 20 : 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: small ? 10 : 12,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}