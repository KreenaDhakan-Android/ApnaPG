
import 'package:flutter/material.dart';

class PgManagementScreen extends StatefulWidget {
  const PgManagementScreen({super.key});

  @override
  State<PgManagementScreen> createState() =>
      _PgManagementScreenState();
}

class _PgManagementScreenState
    extends State<PgManagementScreen> {

  final TextEditingController searchController =
  TextEditingController();

  final List<Map<String, dynamic>> pgList = [
    {
      'name': 'Sunrise PG',
      'address': 'Nalasopara East, Mumbai',
      'contact': '9876543210',
      'rooms': 30,
      'occupied': 45,
      'available': 15,
      'type': 'Boys PG',
    },
    {
      'name': 'Green Valley PG',
      'address': 'Vasai West, Mumbai',
      'contact': '9876543211',
      'rooms': 25,
      'occupied': 35,
      'available': 10,
      'type': 'Girls PG',
    },
    {
      'name': 'Comfort Stay PG',
      'address': 'Virar East, Mumbai',
      'contact': '9876543212',
      'rooms': 20,
      'occupied': 28,
      'available': 12,
      'type': 'Boys PG',
    },
  ];

  String searchQuery = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = pgList.where((pg) {
      return pg['name']
          .toString()
          .toLowerCase()
          .contains(searchQuery.toLowerCase());
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Header
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PG Management',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A5F),
                      ),
                    ),
                    SizedBox(height: 7),
                    Text(
                      'Manage all your registered PG properties.',
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Add PG functionality will be added later.',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Add New PG'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF06498E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          // Total PGs
          Container(
            width: 250,
            padding: const EdgeInsets.all(20),
            decoration: _cardDecoration(),
            child: const Row(
              children: [
                CircleAvatar(
                  backgroundColor: Color(0xFFEAF3FF),
                  child: Icon(
                    Icons.apartment,
                    color: Color(0xFF06498E),
                  ),
                ),
                SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total PGs',
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      '03',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF06498E),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // Search
          SizedBox(
            width: 400,
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search PG by name...',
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

          const SizedBox(height: 25),

          // PG Cards
          LayoutBuilder(
            builder: (context, constraints) {
              int columns =
              constraints.maxWidth > 1100
                  ? 3
                  : constraints.maxWidth > 650
                  ? 2
                  : 1;

              return GridView.builder(
                shrinkWrap: true,
                physics:
                const NeverScrollableScrollPhysics(),
                itemCount: filteredList.length,
                gridDelegate:
                SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  mainAxisExtent: 300,
                ),
                itemBuilder: (context, index) {
                  final pg = filteredList[index];

                  return _buildPgCard(pg);
                },
              );
            },
          ),

          if (filteredList.isEmpty)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Center(
                child: Text('No PGs found.'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPgCard(Map<String, dynamic> pg) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF3FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.apartment,
                  color: Color(0xFF06498E),
                  size: 25,
                ),
              ),

              const Spacer(),

              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Edit PG coming soon.'),
                      ),
                    );
                  } else if (value == 'delete') {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Delete PG coming soon.'),
                      ),
                    );
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit PG'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete PG'),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 15),

          Text(
            pg['name'],
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E3A5F),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            pg['address'],
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            pg['type'],
            style: const TextStyle(
              color: Color(0xFF06498E),
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),

          const Divider(height: 25),

          Row(
            mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
            children: [
              _pgInfo('Rooms', '${pg['rooms']}'),
              _pgInfo('Occupied', '${pg['occupied']}'),
              _pgInfo('Available', '${pg['available']}'),
            ],
          ),

          const Spacer(),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Opening ${pg['name']} details soon.',
                    ),
                  ),
                );
              },
              child: const Text('View Details'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pgInfo(String title, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF06498E),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(15),
    boxShadow: [
      BoxShadow(
        color: Colors.blue.withOpacity(0.05),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ],
  );
}
