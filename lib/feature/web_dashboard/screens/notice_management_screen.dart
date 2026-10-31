
import 'package:flutter/material.dart';

class NoticeManagementScreen extends StatefulWidget {
  const NoticeManagementScreen({super.key});

  @override
  State<NoticeManagementScreen> createState() =>
      _NoticeManagementScreenState();
}

class _NoticeManagementScreenState extends State<NoticeManagementScreen> {
  final TextEditingController searchController = TextEditingController();

  final List<Map<String, dynamic>> notices = [
    {
      'title': 'Monthly Rent Reminder',
      'description': 'Residents are requested to pay their monthly rent.',
      'pg': 'All PGs',
      'category': 'Payment',
      'date': '25 Oct 2026',
      'status': 'Published',
    },
    {
      'title': 'Water Tank Cleaning',
      'description': 'Water supply may be interrupted during cleaning.',
      'pg': 'Sunrise PG',
      'category': 'Maintenance',
      'date': '26 Oct 2026',
      'status': 'Published',
    },
    {
      'title': 'Festival Holiday Notice',
      'description': 'Special arrangements will be made for the festival.',
      'pg': 'Green Valley PG',
      'category': 'General',
      'date': '27 Oct 2026',
      'status': 'Draft',
    },
    {
      'title': 'Electricity Maintenance',
      'description': 'Electricity will be unavailable for a short period.',
      'pg': 'Comfort Stay PG',
      'category': 'Maintenance',
      'date': '28 Oct 2026',
      'status': 'Published',
    },
  ];

  List<Map<String, dynamic>> get filteredNotices {
    final query = searchController.text.toLowerCase();

    return notices.where((notice) {
      return notice['title'].toString().toLowerCase().contains(query) ||
          notice['pg'].toString().toLowerCase().contains(query) ||
          notice['category'].toString().toLowerCase().contains(query);
    }).toList();
  }

  int get publishedCount =>
      notices.where((n) => n['status'] == 'Published').length;

  int get draftCount =>
      notices.where((n) => n['status'] == 'Draft').length;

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
                    'Notice Management',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A5F),
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Create and manage announcements for your residents',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () => _showNoticeDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Create Notice'),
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
                    'Total Notices',
                    notices.length.toString(),
                    Icons.campaign_outlined,
                    cardWidth,
                  ),
                  _statCard(
                    'Published',
                    publishedCount.toString(),
                    Icons.check_circle_outline,
                    cardWidth,
                  ),
                  _statCard(
                    'Drafts',
                    draftCount.toString(),
                    Icons.drafts_outlined,
                    cardWidth,
                  ),
                  _statCard(
                    'PGs Covered',
                    notices.map((n) => n['pg']).toSet().length.toString(),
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
                hintText: 'Search notice, category or PG...',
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

          // Notices table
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
                        DataColumn(label: Text('Notice Title')),
                        DataColumn(label: Text('Description')),
                        DataColumn(label: Text('PG')),
                        DataColumn(label: Text('Category')),
                        DataColumn(label: Text('Date')),
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('Action')),
                      ],
                      rows: filteredNotices.map((notice) {
                        final isPublished = notice['status'] == 'Published';

                        return DataRow(
                          cells: [
                            DataCell(
                              Text(
                                notice['title'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            DataCell(
                              SizedBox(
                                width: 220,
                                child: Text(
                                  notice['description'],
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            DataCell(Text(notice['pg'])),
                            DataCell(Text(notice['category'])),
                            DataCell(Text(notice['date'])),
                            DataCell(
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isPublished
                                      ? const Color(0xFFE8F5E9)
                                      : const Color(0xFFFFF3E0),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  notice['status'],
                                  style: TextStyle(
                                    color: isPublished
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
                                  if (value == 'Publish') {
                                    setState(() {
                                      notice['status'] = 'Published';
                                    });
                                  } else if (value == 'Delete') {
                                    setState(() {
                                      notices.remove(notice);
                                    });
                                  } else {
                                    _showNoticeDetails(context, notice);
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'View',
                                    child: Text('View Details'),
                                  ),
                                  if (!isPublished)
                                    const PopupMenuItem(
                                      value: 'Publish',
                                      child: Text('Publish Notice'),
                                    ),
                                  const PopupMenuItem(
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

  void _showNoticeDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();

    String selectedPg = 'All PGs';
    String selectedCategory = 'General';
    String selectedStatus = 'Draft';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Create New Notice'),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: 'Notice Title',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: descriptionController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Description',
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
                          'All PGs',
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
                          'General',
                          'Payment',
                          'Maintenance',
                          'Rules',
                          'Events',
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
                        value: selectedStatus,
                        decoration: const InputDecoration(
                          labelText: 'Notice Status',
                          border: OutlineInputBorder(),
                        ),
                        items: ['Draft', 'Published'].map((status) {
                          return DropdownMenuItem(
                            value: status,
                            child: Text(status),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(
                                  () => selectedStatus = value,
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
                    final description =
                    descriptionController.text.trim();

                    if (title.isEmpty || description.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please fill all required fields'),
                        ),
                      );
                      return;
                    }

                    setState(() {
                      notices.add({
                        'title': title,
                        'description': description,
                        'pg': selectedPg,
                        'category': selectedCategory,
                        'date': '31 Oct 2026',
                        'status': selectedStatus,
                      });
                    });

                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Save Notice'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      titleController.dispose();
      descriptionController.dispose();
    });
  }

  void _showNoticeDetails(
      BuildContext context,
      Map<String, dynamic> notice,
      ) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(notice['title']),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(notice['description']),
              const SizedBox(height: 16),
              Text('PG: ${notice['pg']}'),
              Text('Category: ${notice['category']}'),
              Text('Date: ${notice['date']}'),
              Text('Status: ${notice['status']}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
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
