
import 'package:flutter/material.dart';

class WebDashboardScreen extends StatelessWidget {
  const WebDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome Back, Owner 👋',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E3A5F),
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Here is what is happening with your PG business today.',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 25),

          // Statistics Cards
          LayoutBuilder(
            builder: (context, constraints) {
              int columns = constraints.maxWidth > 1100
                  ? 4
                  : constraints.maxWidth > 650
                  ? 2
                  : 1;

              return GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 2.1,
                children: const [
                  _StatCard(
                    title: 'Total PGs',
                    value: '04',
                    icon: Icons.apartment,
                    color: Color(0xFF2563EB),
                  ),
                  _StatCard(
                    title: 'Total Rooms',
                    value: '120',
                    icon: Icons.meeting_room,
                    color: Color(0xFF0891B2),
                  ),
                  _StatCard(
                    title: 'Total Residents',
                    value: '95',
                    icon: Icons.people,
                    color: Color(0xFF16A34A),
                  ),
                  _StatCard(
                    title: 'Available Beds',
                    value: '25',
                    icon: Icons.bed,
                    color: Color(0xFF9333EA),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 25),

          // Financial Cards
          Row(
            children: const [
              Expanded(
                child: _FinancialCard(
                  title: 'Monthly Revenue',
                  amount: '₹2,45,000',
                  icon: Icons.trending_up,
                  color: Color(0xFF16A34A),
                ),
              ),
              SizedBox(width: 15),
              Expanded(
                child: _FinancialCard(
                  title: 'Pending Payments',
                  amount: '₹35,000',
                  icon: Icons.pending_actions,
                  color: Color(0xFFEA580C),
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          // Occupancy Section
          const Text(
            'Occupancy Overview',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E3A5F),
            ),
          ),

          const SizedBox(height: 15),

          _buildOccupancyCard(),

          const SizedBox(height: 25),

          // Recent Activities
          const Text(
            'Recent Activities',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E3A5F),
            ),
          ),

          const SizedBox(height: 15),

          _buildActivityCard(),
        ],
      ),
    );
  }

  Widget _buildOccupancyCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Overall Bed Occupancy',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 18),

          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Occupied Beds'),
              Text(
                '79%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF06498E),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: const LinearProgressIndicator(
              value: 0.79,
              minHeight: 12,
              backgroundColor: Color(0xFFE2E8F0),
              valueColor: AlwaysStoppedAnimation(
                Color(0xFF06498E),
              ),
            ),
          ),

          const SizedBox(height: 15),

          const Text(
            '95 occupied beds out of 120 total beds',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCard() {
    final activities = [
      {
        'title': 'New resident added',
        'subtitle': 'Room 102 • Sunrise PG',
        'time': '10 minutes ago',
        'icon': Icons.person_add_alt_1,
      },
      {
        'title': 'Payment received',
        'subtitle': '₹8,000 • Green Valley PG',
        'time': '1 hour ago',
        'icon': Icons.payments_outlined,
      },
      {
        'title': 'New complaint received',
        'subtitle': 'Water supply issue • Sunrise PG',
        'time': '3 hours ago',
        'icon': Icons.report_problem_outlined,
      },
    ];

    return Container(
      decoration: _cardDecoration(),
      child: Column(
        children: activities.map((activity) {
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 8,
            ),
            leading: CircleAvatar(
              backgroundColor: const Color(0xFFEAF3FF),
              child: Icon(
                activity['icon'] as IconData,
                color: const Color(0xFF06498E),
              ),
            ),
            title: Text(
              activity['title'] as String,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              activity['subtitle'] as String,
            ),
            trailing: Text(
              activity['time'] as String,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 25),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 7),

                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A5F),
                    ),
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

class _FinancialCard extends StatelessWidget {
  final String title;
  final String amount;
  final IconData icon;
  final Color color;

  const _FinancialCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                FittedBox(
                  child: Text(
                    amount,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A5F),
                    ),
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
