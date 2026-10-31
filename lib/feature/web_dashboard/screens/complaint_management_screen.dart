
import 'package:flutter/material.dart';

class ComplaintManagementScreen extends StatefulWidget {
  const ComplaintManagementScreen({super.key});

  @override
  State<ComplaintManagementScreen> createState() =>
      _ComplaintManagementScreenState();
}

class _ComplaintManagementScreenState
    extends State<ComplaintManagementScreen> {
  final TextEditingController searchController = TextEditingController();

  final List<Map<String, dynamic>> complaints = [
    {
      'title': 'Water Supply Issue',
      'resident': 'Rahul Sharma',
      'pg': 'Sunrise PG',
      'category': 'Maintenance',
      'date': '20 Oct 2026',
      'priority': 'High',
      'status': 'Pending',
    },
    {
      'title': 'Wi-Fi Not Working',
      'resident': 'Priya Patel',
      'pg': 'Sunrise PG',
      'category': 'Internet',
      'date': '21 Oct 2026',
      'priority': 'Medium',
      'status': 'In Progress',
    },
    {
      'title': 'Room Cleaning Required',
      'resident': 'Amit Verma',
      'pg': 'Green Valley PG',
      'category': 'Housekeeping',
      'date': '22 Oct 2026',
      'priority': 'Low',
      'status': 'Resolved',
    },
    {
      'title': 'AC Not Cooling',
      'resident': 'Sneha Shah',
      'pg': 'Green Valley PG',
      'category': 'Maintenance',
      'date': '23 Oct 2026',
      'priority': 'High',
      'status': 'Pending',
    },
    {
      'title': 'Bathroom Leakage',
      'resident': 'Karan Mehta',
      'pg': 'Comfort Stay PG',
      'category': 'Plumbing',
      'date': '24 Oct 2026',
      'priority': 'Medium',
      'status': 'In Progress',
    },
  ];

  List<Map<String, dynamic>> get filteredComplaints {
    final query = searchController.text.toLowerCase();

    return complaints.where((complaint) {
      return complaint['title'].toString().toLowerCase().contains(query) ||
          complaint['resident'].toString().toLowerCase().contains(query) ||
          complaint['pg'].toString().toLowerCase().contains(query) ||
          complaint['category'].toString().toLowerCase().contains(query);
    }).toList();
  }

  int get pendingCount =>
      complaints.where((c) => c['status'] == 'Pending').length;

  int get inProgressCount =>
      complaints.where((c) => c['status'] == 'In Progress').length;

  int get resolvedCount =>
      complaints.where((c) => c['status'] == 'Resolved').length;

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
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Complaint Management',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E3A5F),
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Review and track resident complaints',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF64748B),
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
                    'Total Complaints',
                    complaints.length.toString(),
                    Icons.report_problem_outlined,
                    cardWidth,
                  ),
                  _statCard(
                    'Pending',
                    pendingCount.toString(),
                    Icons.pending_actions,
                    cardWidth,
                  ),
                  _statCard(
                    'In Progress',
                    inProgressCount.toString(),
                    Icons.autorenew,
                    cardWidth,
                  ),
                  _statCard(
                    'Resolved',
                    resolvedCount.toString(),
                    Icons.check_circle_outline,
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
                hintText: 'Search complaint, resident or PG...',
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

          // Complaints table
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
                        DataColumn(label: Text('Complaint')),
                        DataColumn(label: Text('Resident')),
                        DataColumn(label: Text('PG Name')),
                        DataColumn(label: Text('Category')),
                        DataColumn(label: Text('Date')),
                        DataColumn(label: Text('Priority')),
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('Action')),
                      ],
                      rows: filteredComplaints.map((complaint) {
                        return DataRow(
                          cells: [
                            DataCell(
                              Text(
                                complaint['title'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            DataCell(Text(complaint['resident'])),
                            DataCell(Text(complaint['pg'])),
                            DataCell(Text(complaint['category'])),
                            DataCell(Text(complaint['date'])),
                            DataCell(
                              _statusChip(
                                complaint['priority'],
                                _priorityColor(complaint['priority']),
                              ),
                            ),
                            DataCell(
                              _statusChip(
                                complaint['status'],
                                _complaintStatusColor(complaint['status']),
                              ),
                            ),
                            DataCell(
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'Resolved') {
                                    setState(() {
                                      complaint['status'] = 'Resolved';
                                    });
                                  } else if (value == 'In Progress') {
                                    setState(() {
                                      complaint['status'] = 'In Progress';
                                    });
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Viewing ${complaint['title']}',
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
                                    value: 'In Progress',
                                    child: Text('Mark In Progress'),
                                  ),
                                  PopupMenuItem(
                                    value: 'Resolved',
                                    child: Text('Mark Resolved'),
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

  Widget _statusChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'High':
        return Colors.red;
      case 'Medium':
        return Colors.orange.shade800;
      default:
        return Colors.green;
    }
  }

  Color _complaintStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.red;
      case 'In Progress':
        return Colors.orange.shade800;
      default:
        return Colors.green;
    }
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
