import 'package:flutter/material.dart';
import '../../models/order_item.dart';

class SplitBillDialog extends StatefulWidget {
  final List<OrderItem> items;
  final double totalAmount;
  final Function(List<double> amounts, List<List<OrderItem>> splits) onConfirm;

  const SplitBillDialog({
    super.key,
    required this.items,
    required this.totalAmount,
    required this.onConfirm,
  });

  @override
  State<SplitBillDialog> createState() => _SplitBillDialogState();
}

class _SplitBillDialogState extends State<SplitBillDialog> {
  int _numberOfPersons = 2;
  List<double> _customAmounts = [];
  List<List<OrderItem>> _customItems = [];
  bool _equalSplit = true;
  int? _selectedPersonForItems;

  @override
  void initState() {
    super.initState();
    _resetSplit();
  }

  void _resetSplit() {
    _customAmounts = List.filled(_numberOfPersons, widget.totalAmount / _numberOfPersons);
    _customItems = List.generate(
      _numberOfPersons,
          (index) => [],
    );
  }

  void _updateNumberOfPersons(int newCount) {
    setState(() {
      _numberOfPersons = newCount;
      _resetSplit();
    });
  }

  void _updateAmount(int personIndex, double newAmount) {
    setState(() {
      _customAmounts[personIndex] = newAmount;
    });
  }

  void _addItemToPerson(int personIndex, OrderItem item) {
    setState(() {
      _customItems[personIndex].add(item);
      _recalculateAmountsFromItems();
    });
  }

  void _removeItemFromPerson(int personIndex, OrderItem item) {
    setState(() {
      _customItems[personIndex].removeWhere((i) => i.id == item.id);
      _recalculateAmountsFromItems();
    });
  }

  void _recalculateAmountsFromItems() {
    for (int i = 0; i < _numberOfPersons; i++) {
      _customAmounts[i] = _customItems[i].fold(0.0, (sum, item) => sum + item.total);
    }
  }

  void _confirmSplit() {
    // Provjeri da li su svi iznosi pokriveni
    final totalSplit = _customAmounts.fold(0.0, (sum, amount) => sum + amount);
    if ((totalSplit - widget.totalAmount).abs() > 0.01) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Upozorenje: Zbir podjela (${totalSplit.toStringAsFixed(2)} RSD) nije jednak ukupnom iznosu (${widget.totalAmount.toStringAsFixed(2)} RSD)',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    widget.onConfirm(_customAmounts, _customItems);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: double.maxFinite,
        constraints: const BoxConstraints(maxHeight: 600),
        child: Column(
          children: [
            // Zaglavlje
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.deepPurple,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: const Row(
                children: [
                  Icon(Icons.people_alt, color: Colors.white),
                  SizedBox(width: 12),
                  Text(
                    'Podjela računa',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            // Tijelo
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Ukupan iznos
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Ukupan račun:',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${widget.totalAmount.toStringAsFixed(2)} RSD',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Način podjele
                    Row(
                      children: [
                        const Text('Podjela:'),
                        const SizedBox(width: 16),
                        ChoiceChip(
                          label: const Text('Jednako'),
                          selected: _equalSplit,
                          onSelected: (selected) {
                            setState(() {
                              _equalSplit = true;
                              _resetSplit();
                            });
                          },
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Po stavkama'),
                          selected: !_equalSplit,
                          onSelected: (selected) {
                            setState(() {
                              _equalSplit = false;
                              _resetSplit();
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Broj osoba
                    Row(
                      children: [
                        const Text('Broj osoba:'),
                        const SizedBox(width: 16),
                        IconButton(
                          icon: const Icon(Icons.remove_circle),
                          onPressed: () {
                            if (_numberOfPersons > 2) {
                              _updateNumberOfPersons(_numberOfPersons - 1);
                            }
                          },
                        ),
                        Text(
                          '$_numberOfPersons',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle),
                          onPressed: () {
                            if (_numberOfPersons < 10) {
                              _updateNumberOfPersons(_numberOfPersons + 1);
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Lista osoba sa iznosima
                    Expanded(
                      child: DefaultTabController(
                        length: _numberOfPersons,
                        child: Column(
                          children: [
                            TabBar(
                              isScrollable: true,
                              tabs: List.generate(
                                _numberOfPersons,
                                    (index) => Tab(text: 'Osoba ${index + 1}'),
                              ),
                            ),
                            Expanded(
                              child: TabBarView(
                                children: List.generate(
                                  _numberOfPersons,
                                      (index) => _PersonSplitCard(
                                    personIndex: index,
                                    amount: _customAmounts[index],
                                    items: _customItems[index],
                                    totalAmount: widget.totalAmount,
                                    onAmountChanged: (newAmount) => _updateAmount(index, newAmount),
                                    allItems: widget.items,
                                    onAddItem: (item) => _addItemToPerson(index, item),
                                    onRemoveItem: (item) => _removeItemFromPerson(index, item),
                                    isEqualSplit: _equalSplit,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Dugmad
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey.shade300)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Odustani'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _confirmSplit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Potvrdi podjelu'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonSplitCard extends StatelessWidget {
  final int personIndex;
  final double amount;
  final List<OrderItem> items;
  final double totalAmount;
  final Function(double) onAmountChanged;
  final List<OrderItem> allItems;
  final Function(OrderItem) onAddItem;
  final Function(OrderItem) onRemoveItem;
  final bool isEqualSplit;

  const _PersonSplitCard({
    required this.personIndex,
    required this.amount,
    required this.items,
    required this.totalAmount,
    required this.onAmountChanged,
    required this.allItems,
    required this.onAddItem,
    required this.onRemoveItem,
    required this.isEqualSplit,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          // Iznos za ovu osobu
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Text(
                  'Iznos za plaćanje:',
                  style: TextStyle(fontSize: 14),
                ),
                if (!isEqualSplit)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove, size: 20),
                        onPressed: () {
                          if (amount > 0) {
                            onAmountChanged(amount - 10);
                          }
                        },
                      ),
                      Text(
                        '${amount.toStringAsFixed(2)} RSD',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add, size: 20),
                        onPressed: () {
                          if (amount < totalAmount) {
                            onAmountChanged(amount + 10);
                          }
                        },
                      ),
                    ],
                  ),
                if (isEqualSplit)
                  Text(
                    '${amount.toStringAsFixed(2)} RSD',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Stavke koje pripadaju ovoj osobi
          const Text(
            'Stavke za ovu osobu:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Nema dodijeljenih stavki',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ...items.map((item) => Card(
            margin: const EdgeInsets.only(bottom: 4),
            child: ListTile(
              title: Text(item.name),
              subtitle: Text('${item.quantity}x ${item.price.toStringAsFixed(2)} RSD'),
              trailing: IconButton(
                icon: const Icon(Icons.remove_circle, color: Colors.red),
                onPressed: () => onRemoveItem(item),
              ),
              dense: true,
            ),
          )),
          const SizedBox(height: 12),
          // Dugme za dodavanje stavki
          const Text(
            'Dodaj stavku ovoj osobi:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: allItems.map((item) {
              final bool alreadyAdded = items.any((i) => i.id == item.id);
              return FilterChip(
                label: Text('${item.name} (${item.price.toStringAsFixed(2)} RSD)'),
                selected: alreadyAdded,
                onSelected: (selected) {
                  if (selected && !alreadyAdded) {
                    onAddItem(item);
                  } else if (!selected && alreadyAdded) {
                    onRemoveItem(item);
                  }
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}