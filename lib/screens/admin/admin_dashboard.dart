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
    // PROMENJENO: Sada imamo 4 taba
    _tabController = TabController(length: 4, vsync: this);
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
          isScrollable: true,
          tabs: const [
            Tab(text: '📋 Meni', icon: Icon(Icons.restaurant_menu)),
            Tab(text: '🪑 Stolovi', icon: Icon(Icons.table_restaurant)),
            Tab(text: '🧑‍🍳 Konobari', icon: Icon(Icons.people)),
            Tab(text: '📊 Statistika', icon: Icon(Icons.bar_chart)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          MenuManagementTab(),
          TablesManagementTab(),
          WaitersManagementTab(), // NOVI TAB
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
                decoration: const InputDecoration(labelText: 'Naziv proizvoda', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Cijena (RSD)', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<MenuCategory>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(labelText: 'Kategorija', border: OutlineInputBorder()),
                items: MenuCategory.values.map((category) {
                  return DropdownMenuItem(value: category, child: Text(category.displayName));
                }).toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _selectedCategory = value);
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _addOrUpdateItem(menuProvider),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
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
                      IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _editItem(item)),
                      IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteItem(menuProvider, item)),
                      Switch(value: item.isAvailable, onChanged: (_) => menuProvider.toggleAvailability(item.id)),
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
    if (_tableNumberController.text.isEmpty) return;

    final number = int.tryParse(_tableNumberController.text);
    if (number == null) return;

    final exists = provider.tables.any((t) => t.number == number);
    if (exists) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sto broj $number već postoji')));
      return;
    }

    final noviSto = CafeTable(id: number, number: number, isOccupied: false, orders: [], totalAmount: 0.0);
    provider.addTable(noviSto);
    _tableNumberController.clear();
  }

  void _deleteTable(TableProvider provider, CafeTable table) {
    provider.deleteTable(table.id);
  }

  @override
  Widget build(BuildContext context) {
    final tableProvider = Provider.of<TableProvider>(context);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _tableNumberController,
                  decoration: const InputDecoration(labelText: 'Broj stola', border: OutlineInputBorder()),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () => _addTable(tableProvider),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                child: const Text('Dodaj sto'),
              ),
            ],
          ),
        ),
        Expanded(
          child: tableProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 1, crossAxisSpacing: 16, mainAxisSpacing: 16),
            itemCount: tableProvider.tables.length,
            itemBuilder: (context, index) {
              final table = tableProvider.tables[index];
              return Card(
                elevation: 4,
                color: table.isOccupied ? Colors.red.shade100 : Colors.green.shade100,
                child: Stack(
                  children: [
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.table_restaurant, size: 40, color: table.isOccupied ? Colors.red.shade700 : Colors.green.shade700),
                          Text('Sto ${table.number}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 4, right: 4,
                      child: IconButton(icon: const Icon(Icons.delete, size: 20, color: Colors.red), onPressed: () => _deleteTable(tableProvider, table)),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ==================== TAB 3: UPRAVLJANJE Konobarima ====================

class WaitersManagementTab extends StatefulWidget {
  const WaitersManagementTab({super.key});

  @override
  State<WaitersManagementTab> createState() => _WaitersManagementTabState();
}

class _WaitersManagementTabState extends State<WaitersManagementTab> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _addWaiter(AuthProvider provider) {
    if (_fullNameController.text.isEmpty || _usernameController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Popunite sva polja!')));
      return;
    }

    provider.addWaiter(
      _fullNameController.text,
      _usernameController.text,
      _passwordController.text,
    );

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Konobar uspešno dodat!')));

    _fullNameController.clear();
    _usernameController.clear();
    _passwordController.clear();
  }

  void _deleteWaiter(AuthProvider provider, String id, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Brisanje konobara'),
        content: Text('Da li ste sigurni da želite da obrišete konobara $name?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Odustani')),
          TextButton(
            onPressed: () {
              provider.deleteWaiter(id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Konobar obrisan')));
            },
            child: const Text('Obriši', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final waiters = authProvider.allWaiters;

    return Column(
      children: [
        // Forma za dodavanje konobara
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Dodaj novog konobara', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                controller: _fullNameController,
                decoration: const InputDecoration(labelText: 'Ime i prezime', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _usernameController,
                      decoration: const InputDecoration(labelText: 'Korisničko ime', border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _passwordController,
                      decoration: const InputDecoration(labelText: 'Lozinka', border: OutlineInputBorder()),
                      obscureText: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => _addWaiter(authProvider),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)),
                child: const Text('DODAJ KONOBARA', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),

        // Lista postojećih kONOBARA
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: waiters.length,
            itemBuilder: (context, index) {
              final waiter = waiters[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.deepPurple,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  title: Text(waiter.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Korisničko ime: ${waiter.username}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteWaiter(authProvider, waiter.id, waiter.fullName),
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

// ==================== TAB 4: STATISTIKA ====================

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
            const Text('Statistika kafića', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(child: _StatCard(title: 'Ukupno', value: ukupnoStolova.toString(), icon: Icons.table_restaurant, color: Colors.blue)),
                const SizedBox(width: 16),
                Expanded(child: _StatCard(title: 'Slobodno', value: slobodniStolovi.toString(), icon: Icons.check_circle, color: Colors.green)),
                const SizedBox(width: 16),
                Expanded(child: _StatCard(title: 'Zauzeto', value: zauzetiStolovi.toString(), icon: Icons.table_restaurant, color: Colors.red)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 40, color: color),
            Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
            Text(title, style: TextStyle(fontSize: 12, color: Colors.grey.shade600), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}