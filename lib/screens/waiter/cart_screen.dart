import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/table_provider.dart';
import '../../models/order_item.dart';
import 'split_bill_dialog.dart';
import '../../services/pdf_service.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);
    final tableProvider = Provider.of<TableProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Korpa'),
        centerTitle: true,
      ),
      body: orderProvider.currentOrder.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart, size: 80, color: Colors.grey),
            SizedBox(height: 20),
            Text(
              'Korpa je prazna',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text('Dodajte proizvode iz menija'),
          ],
        ),
      )
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: orderProvider.currentOrder.length,
              itemBuilder: (context, index) {
                final item = orderProvider.currentOrder[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                orderProvider.removeFromOrder(item.id);
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${item.price.toStringAsFixed(2)} RSD x ${item.quantity}',
                              style: const TextStyle(fontSize: 16),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove, size: 20),
                                  onPressed: () {
                                    if (item.quantity > 1) {
                                      orderProvider.updateQuantity(
                                        item.id,
                                        item.quantity - 1,
                                      );
                                    } else {
                                      orderProvider.removeFromOrder(item.id);
                                    }
                                  },
                                ),
                                Text(
                                  '${item.quantity}',
                                  style: const TextStyle(fontSize: 16),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add, size: 20),
                                  onPressed: () {
                                    orderProvider.updateQuantity(
                                      item.id,
                                      item.quantity + 1,
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Ukupno: ${item.total.toStringAsFixed(2)} RSD',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade300,
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Ukupno:',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${orderProvider.totalAmount.toStringAsFixed(2)} RSD',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Dugme za nastavak poručivanja
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Nastavi sa poručivanjem'),
                  ),
                ),

                const SizedBox(height: 12),

                // DUGME ZA OSLOBAĐANJE STOLA (BEZ RAČUNA)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final tableId = orderProvider.currentTableId;
                      if (tableId == null) return;

                      final table = tableProvider.getTableById(tableId);
                      if (table == null) return;

                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('⚠️ Oslobodi sto'),
                          content: Text(
                            'Da li ste sigurni da želite osloboditi sto ${table.number}?\n\n'
                                'Sve neposlane porudžbine za ovaj sto će biti izgubljene!',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('ODUSTANI'),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('OSLOBODI STO'),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        await tableProvider.releaseTable(tableId);
                        orderProvider.clearOrder();

                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('✅ Sto ${table.number} je oslobođen!'),
                              backgroundColor: Colors.orange,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.orange,
                      side: const BorderSide(color: Colors.orange),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: const Icon(Icons.clear_all),
                    label: const Text('OSLOBODI STO (BEZ RAČUNA)'),
                  ),
                ),

                const SizedBox(height: 12),

                // DUGME ZA PODJELU RAČUNA (SPLIT BILL)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final tableId = orderProvider.currentTableId;
                      if (tableId == null) return;

                      final result = await showDialog<Map<String, dynamic>>(
                        context: context,
                        builder: (context) => SplitBillDialog(
                          items: orderProvider.currentOrder,
                          totalAmount: orderProvider.totalAmount,
                          onConfirm: (amounts, splits) {
                            Navigator.pop(context, {
                              'amounts': amounts,
                              'splits': splits,
                            });
                          },
                        ),
                      );

                      if (result != null && context.mounted) {
                        final amounts = result['amounts'] as List<double>;
                        final splits = result['splits'] as List<dynamic>;

                        // Pretvori splits u List<List<OrderItem>>
                        final List<List<OrderItem>> convertedSplits = [];
                        for (var split in splits) {
                          convertedSplits.add(List<OrderItem>.from(split));
                        }

                        // Prikaži pregled podijeljenih računa
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Podijeljeni računi'),
                            content: SizedBox(
                              width: double.maxFinite,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ...List.generate(amounts.length, (index) {
                                    final splitItems = convertedSplits[index];
                                    return Card(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      child: ListTile(
                                        title: Text('Osoba ${index + 1}'),
                                        subtitle: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text('Iznos: ${amounts[index].toStringAsFixed(2)} RSD'),
                                            if (splitItems.isNotEmpty)
                                              Text(
                                                'Stavke: ${splitItems.map((i) => '${i.quantity}x ${i.name}').join(', ')}',
                                                style: const TextStyle(fontSize: 12),
                                              ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }),
                                  const Divider(),
                                  Text(
                                    'Ukupno: ${amounts.fold(0.0, (sum, a) => sum + a).toStringAsFixed(2)} RSD',
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Zatvori'),
                              ),
                              ElevatedButton(
                                onPressed: () async {
                                  Navigator.pop(context);

                                  // Oslobodi sto nakon podjele
                                  await tableProvider.releaseTable(tableId);
                                  orderProvider.clearOrder();
                                  await tableProvider.loadTables();

                                  if (context.mounted) {
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('✅ Račun podijeljen i sto oslobođen!'),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('ZATVORI STO'),
                              ),
                            ],
                          ),
                        );
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.purple,
                      side: const BorderSide(color: Colors.purple),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: const Icon(Icons.people_alt),
                    label: const Text('PODELI RAČUN'),
                  ),
                ),

                const SizedBox(height: 12),

                // ==================== DUGME ZA PDF RAČUN ====================
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final tableId = orderProvider.currentTableId;
                      if (tableId == null) return;

                      final table = tableProvider.getTableById(tableId);
                      if (table == null) return;

                      try {
                        // Prikaži loading
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Kreiram PDF račun...'),
                            duration: Duration(seconds: 1),
                          ),
                        );

                        // Generiši PDF i podijeli
                        await PdfService.shareReceipt(
                          tableNumber: table.number,
                          items: orderProvider.currentOrder,
                          total: orderProvider.totalAmount,
                          date: DateTime.now(),
                          waiterName: null,
                        );

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('✅ PDF račun je kreiran!'),
                              backgroundColor: Colors.green,
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('❌ Greška: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.teal,
                      side: const BorderSide(color: Colors.teal),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('PDF RAČUN'),
                  ),
                ),

                const SizedBox(height: 12),

                // Dugme za izdavanje računa i zatvaranje stola
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: orderProvider.isLoading
                        ? null
                        : () async {
                      final tableId = orderProvider.currentTableId;
                      if (tableId == null) return;

                      final table = tableProvider.getTableById(tableId);
                      if (table == null) return;

                      showDialog(
                        context: context,
                        builder: (context) => StatefulBuilder(
                          builder: (context, setDialogState) {
                            return AlertDialog(
                              title: const Text('🧾 RAČUN'),
                              content: SizedBox(
                                width: double.maxFinite,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Center(
                                      child: Column(
                                        children: [
                                          Text(
                                            'KONOBAR GO',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text('Kafić'),
                                          SizedBox(height: 8),
                                          Divider(),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      'Sto: ${table.number}',
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      'Datum: ${DateTime.now().toString().substring(0, 19)}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    const SizedBox(height: 8),
                                    const Divider(),
                                    const Text(
                                      'Stavke:',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 8),
                                    ...orderProvider.currentOrder.map((item) {
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 2),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                '${item.quantity}x ${item.name}',
                                                style: const TextStyle(fontSize: 12),
                                              ),
                                            ),
                                            Text(
                                              '${(item.price * item.quantity).toStringAsFixed(2)} RSD',
                                              style: const TextStyle(fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                    const Divider(),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'UKUPNO:',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          '${orderProvider.totalAmount.toStringAsFixed(2)} RSD',
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.green,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    const Text(
                                      'Hvala vam što ste nas posjetili!',
                                      style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                  child: const Text('ODUSTANI'),
                                ),
                                ElevatedButton(
                                  onPressed: () async {
                                    Navigator.pop(context);

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Obrađujem račun...'),
                                        duration: Duration(seconds: 1),
                                      ),
                                    );

                                    final total = await orderProvider.generateBill(tableId);
                                    await tableProvider.loadTables();

                                    if (context.mounted) {
                                      Navigator.pop(context);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('✅ Račun plaćen: $total RSD, sto ${table.number} je slobodan!'),
                                          backgroundColor: Colors.green,
                                          duration: const Duration(seconds: 2),
                                        ),
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('PLAĆENO - ZATVORI STO'),
                                ),
                              ],
                            );
                          },
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('IZDAJ RAČUN I ZATVORI STO'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}