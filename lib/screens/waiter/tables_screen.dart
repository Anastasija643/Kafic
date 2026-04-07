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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                authProvider.currentUser?.fullName ?? 'Kelner',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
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
          crossAxisCount: 2,
          childAspectRatio: 1.0,  // 1:1 odnos za krugove
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
        ),
        itemCount: tableProvider.tables.length,
        itemBuilder: (context, index) {
          final table = tableProvider.tables[index];
          return TableCircle(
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

// KRUG ZA PRIKAZ STOLA (umjesto kvadratne kartice)
class TableCircle extends StatelessWidget {
  final CafeTable table;
  final VoidCallback onTap;

  const TableCircle({
    super.key,
    required this.table,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,  // OVO PRAVI KRUG!
          color: _getStatusColor(),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Centrirani sadržaj
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Ikonica stola
                  Icon(
                    table.isOccupied ? Icons.table_restaurant : Icons.table_bar,
                    size: 40,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 8),
                  // Broj stola
                  Text(
                    '${table.number}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Status
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      table.isOccupied ? 'ZAUZET' : 'SLOBODAN',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (table.isOccupied) ...[
                    const SizedBox(height: 6),
                    Text(
                      _getTimeString(table.occupiedSince),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Indikator za zauzet sto (mala crvena tačka)
            if (table.isOccupied)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.red,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor() {
    if (table.isOccupied) {
      return Colors.red.shade600;  // Zauzet - crveno
    } else {
      return Colors.green.shade600; // Slobodan - zeleno
    }
  }

  String _getTimeString(DateTime? time) {
    if (time == null) return '';
    final difference = DateTime.now().difference(time);
    final minutes = difference.inMinutes;
    if (minutes < 60) {
      return '$minutes min';
    } else {
      final hours = minutes ~/ 60;
      return '$hours h';
    }
  }
}