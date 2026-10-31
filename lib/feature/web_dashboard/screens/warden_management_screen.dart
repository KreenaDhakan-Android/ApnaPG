
import 'package:flutter/material.dart';

class WardenManagementScreen extends StatefulWidget {
  const WardenManagementScreen({super.key});

  @override
  State<WardenManagementScreen> createState() =>
      _WardenManagementScreenState();
}

class _WardenManagementScreenState
    extends State<WardenManagementScreen> {
  final TextEditingController searchController = TextEditingController();

  final List<Map<String, dynamic>> wardens = [
    {
      'name': 'Vikram Singh',
      'email': 'vikram@gmail.com',
      'phone': '9876543210',
      'pg': 'Sunrise PG',
      'assigned': '01 Oct 2026',
      'status': 'Active',
    },
    {
      'name': 'Rohit Patel',
      'email': 'rohit@gmail.com',
      'phone': '9876543211',
      'pg': 'Green Valley PG',
      'assigned': '05 Oct 2026',
      'status': 'Active',
    },
    {
      'name': 'Sanjay Kumar',
      'email': 'sanjay@gmail.com',
      'phone': '9876543212',
      'pg': 'Comfort Stay PG',
      'assigned': '10 Oct 2026',
      'status': 'Inactive',
    },
  ];

  List<Map<String, dynamic>> get filteredWardens {
    final query = searchController.text.toLowerCase();

    return wardens.where((warden) {
      return warden['name'].toString().toLowerCase().contains(query) ||
          warden['email'].toString().toLowerCase().contains(query) ||
          warden['pg'].toString().toLowerCase().contains(query) ||
          warden['phone'].toString().toLowerCase().contains(query);
    }).toList();
  }

  int get activeCount =>
      wardens.where((w) => w['status'] == 'Active').length;

  int get inactiveCount =>
      wardens.where((w) => w['status'] == 'Inactive').length;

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
                    'Warden Management',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A5F),
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Manage wardens assigned to your PG properties',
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
                      content: Text('Add Warden feature coming soon!'),
                    ),
                  );
                },
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Add Warden'),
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
                    'Total Wardens',
                    wardens.length.toString(),
                    Icons.groups_outlined,
                    cardWidth,
                  ),
                  _statCard(
                    'Active Wardens',
                    activeCount.toString(),
                    Icons.verified_user_outlined,
                    cardWidth,
                  ),
                  _statCard(
                    'Inactive Wardens',
                    inactiveCount.toString(),
                    Icons.person_off_outlined,
                    cardWidth,
                  ),
                  _statCard(
                    'PGs Covered',
                    wardens.map((w) => w['pg']).toSet().length.toString(),
                    Icons.apartment_outlined,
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
                hintText: 'Search warden, email, phone or PG...',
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

          // Warden table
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
                        DataColumn(label: Text('Warden')),
                        DataColumn(label: Text('Contact')),
                        DataColumn(label: Text('Assigned PG')),
                        DataColumn(label: Text('Joining Date')),
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('Action')),
                      ],
                      rows: filteredWardens.map((warden) {
                        final isActive = warden['status'] == 'Active';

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
                                      warden['name'][0],
                                      style: const TextStyle(
                                        color: Color(0xFF06498E),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    warden['name'],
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
                                  Text(warden['email']),
                                  Text(
                                    warden['phone'],
                                    style: const TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            DataCell(Text(warden['pg'])),
                            DataCell(Text(warden['assigned'])),
                            DataCell(
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? const Color(0xFFE8F5E9)
                                      : const Color(0xFFFFEEEE),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  warden['status'],
                                  style: TextStyle(
                                    color: isActive
                                        ? Colors.green
                                        : Colors.red,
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
                                        '$value warden ${warden['name']}',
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
