
import 'package:flutter/material.dart';

class RoomManagementScreen extends StatefulWidget {
  const RoomManagementScreen({super.key});

  @override
  State<RoomManagementScreen> createState() =>
      _RoomManagementScreenState();
}

class _RoomManagementScreenState extends State<RoomManagementScreen> {
  final TextEditingController searchController = TextEditingController();

  final List<Map<String, dynamic>> rooms = [
    {
      'room': '101',
      'pg': 'Sunrise PG',
      'type': 'Double Sharing',
      'beds': 2,
      'occupied': 2,
      'status': 'Full',
    },
    {
      'room': '102',
      'pg': 'Sunrise PG',
      'type': 'Triple Sharing',
      'beds': 3,
      'occupied': 2,
      'status': 'Available',
    },
    {
      'room': '201',
      'pg': 'Green Valley PG',
      'type': 'Single Sharing',
      'beds': 1,
      'occupied': 1,
      'status': 'Full',
    },
    {
      'room': '202',
      'pg': 'Green Valley PG',
      'type': 'Double Sharing',
      'beds': 2,
      'occupied': 0,
      'status': 'Available',
    },
    {
      'room': '301',
      'pg': 'Comfort Stay PG',
      'type': 'Triple Sharing',
      'beds': 3,
      'occupied': 1,
      'status': 'Available',
    },
  ];

  List<Map<String, dynamic>> get filteredRooms {
    final query = searchController.text.toLowerCase();

    return rooms.where((room) {
      return room['room'].toString().toLowerCase().contains(query) ||
          room['pg'].toString().toLowerCase().contains(query);
    }).toList();
  }

  int get totalRooms => rooms.length;

  int get occupiedBeds => rooms.fold(
    0,
        (sum, room) => sum + (room['occupied'] as int),
  );

  int get availableBeds => rooms.fold(
    0,
        (sum, room) =>
    sum + (room['beds'] as int) - (room['occupied'] as int),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Room Management',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A5F),
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Manage rooms and monitor bed availability',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Add Room feature coming soon!'),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Add Room'),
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
                    'Total Rooms',
                    totalRooms.toString(),
                    Icons.meeting_room_outlined,
                    cardWidth,
                  ),
                  _statCard(
                    'Occupied Beds',
                    occupiedBeds.toString(),
                    Icons.people_outline,
                    cardWidth,
                  ),
                  _statCard(
                    'Available Beds',
                    availableBeds.toString(),
                    Icons.bed_outlined,
                    cardWidth,
                  ),
                  _statCard(
                    'Full Rooms',
                    rooms.where((r) => r['status'] == 'Full').length.toString(),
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
                hintText: 'Search room number or PG name...',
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

          // Room table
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
                        DataColumn(label: Text('Room No.')),
                        DataColumn(label: Text('PG Name')),
                        DataColumn(label: Text('Room Type')),
                        DataColumn(label: Text('Total Beds')),
                        DataColumn(label: Text('Occupied')),
                        DataColumn(label: Text('Available')),
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('Action')),
                      ],
                      rows: filteredRooms.map((room) {
                        final available =
                            room['beds'] - room['occupied'];

                        final isFull = room['status'] == 'Full';

                        return DataRow(
                          cells: [
                            DataCell(Text(room['room'])),
                            DataCell(Text(room['pg'])),
                            DataCell(Text(room['type'])),
                            DataCell(Text('${room['beds']}')),
                            DataCell(Text('${room['occupied']}')),
                            DataCell(Text('$available')),
                            DataCell(
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isFull
                                      ? const Color(0xFFFFEEEE)
                                      : const Color(0xFFE8F5E9),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  room['status'],
                                  style: TextStyle(
                                    color: isFull
                                        ? Colors.red
                                        : Colors.green,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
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
                                        '$value room ${room['room']}',
                                      ),
                                    ),
                                  );
                                },
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                    value: 'Edit',
                                    child: Text('Edit'),
                                  ),
                                  PopupMenuItem(
                                    value: 'View',
                                    child: Text('View Details'),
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
