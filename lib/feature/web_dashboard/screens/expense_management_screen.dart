
import 'package:flutter/material.dart';

class ExpenseManagementScreen extends StatefulWidget {
  const ExpenseManagementScreen({super.key});

  @override
  State<ExpenseManagementScreen> createState() =>
      _ExpenseManagementScreenState();
}

class _ExpenseManagementScreenState
    extends State<ExpenseManagementScreen> {
  final TextEditingController searchController = TextEditingController();

  final List<Map<String, dynamic>> expenses = [
    {
      'title': 'Electricity Bill',
      'pg': 'Sunrise PG',
      'category': 'Electricity',
      'amount': 4500,
      'date': '02 Oct 2026',
      'payment': 'Online',
    },
    {
      'title': 'Water Bill',
      'pg': 'Sunrise PG',
      'category': 'Water',
      'amount': 1200,
      'date': '05 Oct 2026',
      'payment': 'Cash',
    },
    {
      'title': 'Plumbing Repair',
      'pg': 'Green Valley PG',
      'category': 'Maintenance',
      'amount': 2500,
      'date': '10 Oct 2026',
      'payment': 'Online',
    },
    {
      'title': 'Food Supplies',
      'pg': 'Green Valley PG',
      'category': 'Food',
      'amount': 6500,
      'date': '15 Oct 2026',
      'payment': 'Cash',
    },
    {
      'title': 'Cleaning Supplies',
      'pg': 'Comfort Stay PG',
      'category': 'Housekeeping',
      'amount': 1800,
      'date': '20 Oct 2026',
      'payment': 'Online',
    },
  ];

  List<Map<String, dynamic>> get filteredExpenses {
    final query = searchController.text.toLowerCase();

    return expenses.where((expense) {
      return expense['title'].toString().toLowerCase().contains(query) ||
          expense['pg'].toString().toLowerCase().contains(query) ||
          expense['category'].toString().toLowerCase().contains(query);
    }).toList();
  }

  int get totalExpenses => expenses.fold(
    0,
        (sum, expense) => sum + (expense['amount'] as int),
  );

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF5F9FF),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Expense Management',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A5F),
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Track and manage expenses across your PGs',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddExpenseDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Add Expense'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF06498E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Statistics
          LayoutBuilder(
            builder: (context, constraints) {
              final isSmall = constraints.maxWidth < 700;
              final cardWidth = isSmall
                  ? (constraints.maxWidth - 16) / 2
                  : (constraints.maxWidth - 48) / 4;

              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _statCard(
                    'Total Expenses',
                    '₹$totalExpenses',
                    Icons.account_balance_wallet_outlined,
                    cardWidth,
                  ),
                  _statCard(
                    'Electricity',
                    '₹${_categoryTotal('Electricity')}',
                    Icons.bolt_outlined,
                    cardWidth,
                  ),
                  _statCard(
                    'Maintenance',
                    '₹${_categoryTotal('Maintenance')}',
                    Icons.build_outlined,
                    cardWidth,
                  ),
                  _statCard(
                    'Food',
                    '₹${_categoryTotal('Food')}',
                    Icons.restaurant_outlined,
                    cardWidth,
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 24),

          // Search
          SizedBox(
            width: 350,
            child: TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search expense, category or PG...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFFE2E8F0),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFFE2E8F0),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Expense table
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFE2E8F0),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SingleChildScrollView(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(
                        const Color(0xFFF3F8FF),
                      ),
                      columns: const [
                        DataColumn(label: Text('Expense')),
                        DataColumn(label: Text('PG Name')),
                        DataColumn(label: Text('Category')),
                        DataColumn(label: Text('Amount')),
                        DataColumn(label: Text('Date')),
                        DataColumn(label: Text('Payment Method')),
                        DataColumn(label: Text('Action')),
                      ],
                      rows: filteredExpenses.map((expense) {
                        return DataRow(
                          cells: [
                            DataCell(
                              Text(
                                expense['title'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            DataCell(Text(expense['pg'])),
                            DataCell(Text(expense['category'])),
                            DataCell(
                              Text('₹${expense['amount']}'),
                            ),
                            DataCell(Text(expense['date'])),
                            DataCell(Text(expense['payment'])),
                            DataCell(
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'Delete') {
                                    setState(() {
                                      expenses.remove(expense);
                                    });
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '$value: ${expense['title']}',
                                        ),
                                      ),
                                    );
                                  }
                                },
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                    value: 'View',
                                    child: Text('View Details'),
                                  ),
                                  PopupMenuItem(
                                    value: 'Edit',
                                    child: Text('Edit'),
                                  ),
                                  PopupMenuItem(
                                    value: 'Delete',
                                    child: Text('Delete'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  int _categoryTotal(String category) {
    return expenses
        .where((expense) => expense['category'] == category)
        .fold(
      0,
          (sum, expense) => sum + (expense['amount'] as int),
    );
  }

  void _showAddExpenseDialog(BuildContext context) {
    final titleController = TextEditingController();
    final amountController = TextEditingController();

    String selectedPg = 'Sunrise PG';
    String selectedCategory = 'Electricity';
    String selectedPayment = 'Online';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add New Expense'),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: 'Expense Title',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Amount',
                          prefixText: '₹ ',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: selectedPg,
                        decoration: const InputDecoration(
                          labelText: 'Select PG',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          'Sunrise PG',
                          'Green Valley PG',
                          'Comfort Stay PG',
                        ].map((pg) {
                          return DropdownMenuItem(
                            value: pg,
                            child: Text(pg),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => selectedPg = value);
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          'Electricity',
                          'Water',
                          'Maintenance',
                          'Food',
                          'Housekeeping',
                          'Other',
                        ].map((category) {
                          return DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(
                                  () => selectedCategory = value,
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: selectedPayment,
                        decoration: const InputDecoration(
                          labelText: 'Payment Method',
                          border: OutlineInputBorder(),
                        ),
                        items: ['Online', 'Cash', 'Bank Transfer']
                            .map((method) {
                          return DropdownMenuItem(
                            value: method,
                            child: Text(method),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(
                                  () => selectedPayment = value,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final title = titleController.text.trim();
                    final amount = int.tryParse(
                      amountController.text.trim(),
                    );

                    if (title.isEmpty || amount == null || amount <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Enter a valid title and amount'),
                        ),
                      );
                      return;
                    }

                    setState(() {
                      expenses.add({
                        'title': title,
                        'pg': selectedPg,
                        'category': selectedCategory,
                        'amount': amount,
                        'date': '31 Oct 2026',
                        'payment': selectedPayment,
                      });
                    });

                    titleController.dispose();
                    amountController.dispose();

                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Save Expense'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      titleController.dispose();
      amountController.dispose();
    });
  }

  Widget _statCard(
      String title,
      String value,
      IconData icon,
      double width,
      ) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF3FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF06498E),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A5F),
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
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
