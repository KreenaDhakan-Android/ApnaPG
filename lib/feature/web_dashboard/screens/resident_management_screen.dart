
import 'package:flutter/material.dart';

class ResidentManagementScreen extends StatefulWidget {
  const ResidentManagementScreen({super.key});

  @override
  State<ResidentManagementScreen> createState() =>
      _ResidentManagementScreenState();
}

class _ResidentManagementScreenState
    extends State<ResidentManagementScreen> {
  final TextEditingController searchController = TextEditingController();

  final List<Map<String, dynamic>> residents = [
    {
      'name': 'Rahul Sharma',
      'email': 'rahul@gmail.com',
      'phone': '9876543210',
      'pg': 'Sunrise PG',
      'room': '101',
      'joining': '01 Oct 2026',
      'payment': 'Paid',
    },
    {
      'name': 'Priya Patel',
      'email': 'priya@gmail.com',
      'phone': '9876543211',
      'pg': 'Sunrise PG',
      'room': '102',
      'joining': '05 Oct 2026',
      'payment': 'Pending',
    },
    {
      'name': 'Amit Verma',
      'email': 'amit@gmail.com',
      'phone': '9876543212',
      'pg': 'Green Valley PG',
      'room': '201',
      'joining': '10 Oct 2026',
      'payment': 'Paid',
    },
    {
      'name': 'Sneha Shah',
      'email': 'sneha@gmail.com',
      'phone': '9876543213',
      'pg': 'Green Valley PG',
      'room': '202',
      'joining': '12 Oct 2026',
      'payment': 'Pending',
    },
    {
      'name': 'Karan Mehta',
      'email': 'karan@gmail.com',
      'phone': '9876543214',
      'pg': 'Comfort Stay PG',
      'room': '301',
      'joining': '15 Oct 2026',
      'payment': 'Paid',
    },
  ];

  List<Map<String, dynamic>> get filteredResidents {
    final query = searchController.text.toLowerCase();

    return residents.where((resident) {
      return resident['name'].toString().toLowerCase().contains(query) ||
          resident['email'].toString().toLowerCase().contains(query) ||
          resident['pg'].toString().toLowerCase().contains(query) ||
          resident['room'].toString().toLowerCase().contains(query);
    }).toList();
  }

  int get paidCount =>
      residents.where((r) => r['payment'] == 'Paid').length;

  int get pendingCount =>
      residents.where((r) => r['payment'] == 'Pending').length;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Resident Management',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A5F),
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'View and manage residents across your PGs',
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
                      content: Text('Add Resident feature coming soon!'),
                    ),
                  );
                },
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Add Resident'),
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
                    'Total Residents',
                    residents.length.toString(),
                    Icons.people_outline,
                    cardWidth,
                  ),
                  _statCard(
                    'Active Residents',
                    residents.length.toString(),
                    Icons.person_outline,
                    cardWidth,
                  ),
                  _statCard(
                    'Payments Completed',
                    paidCount.toString(),
                    Icons.check_circle_outline,
                    cardWidth,
                  ),
                  _statCard(
                    'Payments Pending',
                    pendingCount.toString(),
                    Icons.pending_actions,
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
                hintText: 'Search name, email, PG or room...',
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

          // Residents table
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
                        DataColumn(label: Text('Contact')),
                        DataColumn(label: Text('PG Name')),
                        DataColumn(label: Text('Room')),
                        DataColumn(label: Text('Joining Date')),
                        DataColumn(label: Text('Payment Status')),
                        DataColumn(label: Text('Action')),
                      ],
                      rows: filteredResidents.map((resident) {
                        final isPaid = resident['payment'] == 'Paid';

                        return DataRow(
                          cells: [
                            DataCell(
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 17,
                                    backgroundColor:
                                    const Color(0xFFEAF3FF),
                                    child: Text(
                                      resident['name'][0],
                                      style: const TextStyle(
                                        color: Color(0xFF06498E),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    resident['name'],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            DataCell(
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(resident['email']),
                                  Text(
                                    resident['phone'],
                                    style: const TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            DataCell(Text(resident['pg'])),
                            DataCell(Text(resident['room'])),
                            DataCell(Text(resident['joining'])),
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
                                  resident['payment'],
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
                                        '$value: ${resident['name']}',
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
                    fontSize: 22,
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
