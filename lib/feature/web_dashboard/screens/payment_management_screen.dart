
import 'package:flutter/material.dart';

class PaymentManagementScreen extends StatefulWidget {
  const PaymentManagementScreen({super.key});

  @override
  State<PaymentManagementScreen> createState() =>
      _PaymentManagementScreenState();
}

class _PaymentManagementScreenState
    extends State<PaymentManagementScreen> {
  final TextEditingController searchController = TextEditingController();

  final List<Map<String, dynamic>> payments = [
    {
      'resident': 'Rahul Sharma',
      'pg': 'Sunrise PG',
      'room': '101',
      'amount': 8000,
      'method': 'UPI',
      'date': '01 Oct 2026',
      'status': 'Paid',
    },
    {
      'resident': 'Priya Patel',
      'pg': 'Sunrise PG',
      'room': '102',
      'amount': 7500,
      'method': 'Cash',
      'date': '05 Oct 2026',
      'status': 'Pending',
    },
    {
      'resident': 'Amit Verma',
      'pg': 'Green Valley PG',
      'room': '201',
      'amount': 9000,
      'method': 'Bank Transfer',
      'date': '10 Oct 2026',
      'status': 'Paid',
    },
    {
      'resident': 'Sneha Shah',
      'pg': 'Green Valley PG',
      'room': '202',
      'amount': 8500,
      'method': 'UPI',
      'date': '12 Oct 2026',
      'status': 'Pending',
    },
    {
      'resident': 'Karan Mehta',
      'pg': 'Comfort Stay PG',
      'room': '301',
      'amount': 7000,
      'method': 'Cash',
      'date': '15 Oct 2026',
      'status': 'Paid',
    },
  ];

  List<Map<String, dynamic>> get filteredPayments {
    final query = searchController.text.toLowerCase();

    return payments.where((payment) {
      return payment['resident'].toString().toLowerCase().contains(query) ||
          payment['pg'].toString().toLowerCase().contains(query) ||
          payment['room'].toString().toLowerCase().contains(query) ||
          payment['method'].toString().toLowerCase().contains(query);
    }).toList();
  }

  int get totalCollected => payments
      .where((p) => p['status'] == 'Paid')
      .fold(0, (sum, p) => sum + (p['amount'] as int));

  int get pendingAmount => payments
      .where((p) => p['status'] == 'Pending')
      .fold(0, (sum, p) => sum + (p['amount'] as int));

  int get paidCount =>
      payments.where((p) => p['status'] == 'Paid').length;

  int get pendingCount =>
      payments.where((p) => p['status'] == 'Pending').length;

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
                    'Payment Management',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A5F),
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Track rent collections and pending payments',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Record Payment feature coming soon!'),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Record Payment'),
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
                    'Total Collected',
                    '₹${totalCollected.toString()}',
                    Icons.account_balance_wallet_outlined,
                    cardWidth,
                  ),
                  _statCard(
                    'Pending Amount',
                    '₹${pendingAmount.toString()}',
                    Icons.pending_actions,
                    cardWidth,
                  ),
                  _statCard(
                    'Paid Payments',
                    paidCount.toString(),
                    Icons.check_circle_outline,
                    cardWidth,
                  ),
                  _statCard(
                    'Pending Payments',
                    pendingCount.toString(),
                    Icons.schedule,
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
                hintText: 'Search resident, PG, room or method...',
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

          // Payments table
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
                        DataColumn(label: Text('Resident')),
                        DataColumn(label: Text('PG Name')),
                        DataColumn(label: Text('Room')),
                        DataColumn(label: Text('Amount')),
                        DataColumn(label: Text('Method')),
                        DataColumn(label: Text('Date')),
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('Action')),
                      ],
                      rows: filteredPayments.map((payment) {
                        final isPaid = payment['status'] == 'Paid';

                        return DataRow(
                          cells: [
                            DataCell(
                              Text(
                                payment['resident'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            DataCell(Text(payment['pg'])),
                            DataCell(Text(payment['room'])),
                            DataCell(
                              Text('₹${payment['amount']}'),
                            ),
                            DataCell(Text(payment['method'])),
                            DataCell(Text(payment['date'])),
                            DataCell(
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isPaid
                                      ? const Color(0xFFE8F5E9)
                                      : const Color(0xFFFFF3E0),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  payment['status'],
                                  style: TextStyle(
                                    color: isPaid
                                        ? Colors.green
                                        : Colors.orange.shade800,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            DataCell(
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '$value payment for ${payment['resident']}',
                                      ),
                                    ),
                                  );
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
