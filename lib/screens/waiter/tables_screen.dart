import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/table_provider.dart';
import '../../providers/order_provider.dart';
import '../../models/table.dart';
import 'menu_screen.dart';

class TablesScreen extends StatelessWidget {
  const TablesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final tableProvider = Provider.of<TableProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stolovi'),
        centerTitle: true,
        actions: [
          // Ime kelnera
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                authProvider.currentUser?.fullName ?? 'Kelner',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
          // Dugme za odjavu
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Odjava'),
                  content: const Text('Da li ste sigurni da želite da se odjavite?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Odustani'),
                    ),
                    TextButton(
                      onPressed: () {
                        authProvider.logout();
                        Navigator.pushReplacementNamed(context, '/login');
                      },
                      child: const Text('Odjavi se'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: tableProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,  // 2 stola u redu
                childAspectRatio: 0.8,  // Visina malo veća od širine
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: tableProvider.tables.length,
              itemBuilder: (context, index) {
                final table = tableProvider.tables[index];
                return TableCard(
                  table: table,
                  onTap: () => _onTableTap(context, table),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          tableProvider.loadTables();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Osveženo')),
          );
        },
        child: const Icon(Icons.refresh),
      ),
    );
  }

  void _onTableTap(BuildContext context, CafeTable table) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    if (!table.isOccupied) {
      // Slobodan sto - pitaj da li da ga zauzme
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Sto ${table.number}'),
          content: const Text('Da li želite da zauzmete ovaj sto?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Odustani'),
            ),
            TextButton(
              onPressed: () {
                final tableProvider = Provider.of<TableProvider>(
                  context,
                  listen: false,
                );
                tableProvider.occupyTable(
                  table.id,
                  authProvider.currentUser!.id,
                );
                Navigator.pop(context);

                // Postavi trenutni sto i otvori menu
                orderProvider.setCurrentTable(table.id);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MenuScreen(),
                  ),
                );
              },
              child: const Text('Zauzmi'),
            ),
          ],
        ),
      );
    } else {
      // Zauzet sto - idi direkt na menu
      orderProvider.setCurrentTable(table.id);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const MenuScreen(),
        ),
      );
    }
  }
}

// Widget za prikaz jednog stola
class TableCard extends StatelessWidget {
  final CafeTable table;
  final VoidCallback onTap;

  const TableCard({
    super.key,
    required this.table,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: _getStatusColor(),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Ikonica stola
              Icon(
                table.isOccupied ? Icons.table_restaurant : Icons.table_bar,
                size: 60,
                color: Colors.white,
              ),
              const SizedBox(height: 16),

              // Broj stola
              Text(
                'STO ${table.number}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),

              // Status
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  table.isOccupied ? 'ZAUPZET' : 'SLOBODAN',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              if (table.isOccupied) ...[
                const SizedBox(height: 8),
                // Vreme zauzeća
                Text(
                  _getTimeString(table.occupiedSince),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor() {
    if (table.isOccupied) {
      return Colors.red.shade700;  // Zauzet - crveno
    } else {
      return Colors.green.shade700; // Slobodan - zeleno
    }
  }

  String _getTimeString(DateTime? time) {
    if (time == null) return '';
    final difference = DateTime.now().difference(time);
    final minutes = difference.inMinutes;
    if (minutes < 60) {
      return 'Pre $minutes min';
    } else {
      final hours = minutes ~/ 60;
      return 'Pre $hours h';
    }
  }
}