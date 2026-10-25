import 'package:flutter/material.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/screens/add_warden_screen/add_warden_screen.dart';

class WardenScreen extends StatefulWidget {
  const WardenScreen({super.key});

  @override
  State<WardenScreen> createState() => _WardenScreenState();
}

class _WardenScreenState extends State<WardenScreen> {
  String _selectedFilter = 'All';
  String _searchQuery = '';

  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _wardens = [
    {
      'name': 'Rajesh Kumar',
      'phone': '9876543210',
      'email': 'rajesh@example.com',
      'pg': 'Sunrise PG',
      'floor': 'Ground Floor',
      'students': 8,
      'status': 'Active',
      'permissions': ['Student Management', 'Room Management'],
      'joiningDate': DateTime(2026, 1, 10),
    },
    {
      'name': 'Amit Sharma',
      'phone': '9876501234',
      'email': 'amit@example.com',
      'pg': 'Green View PG',
      'floor': '1st Floor',
      'students': 6,
      'status': 'Active',
      'permissions': ['Student Management', 'Attendance Management'],
      'joiningDate': DateTime(2026, 2, 15),
    },
    {
      'name': 'Suresh Yadav',
      'phone': '9876512345',
      'email': 'suresh@example.com',
      'pg': 'Sunrise PG',
      'floor': '2nd Floor',
      'students': 4,
      'status': 'Inactive',
      'permissions': ['Visitor Management'],
      'joiningDate': DateTime(2026, 3, 5),
    },
  ];

  final List<String> _pgOptions = [
    'Sunrise PG',
    'Green View PG',
    'Royal Residency',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // WARDEN COUNTS
  // ------------------------------------------------------------

  int get _activeCount =>
      _wardens.where((warden) => warden['status'] == 'Active').length;

  int get _inactiveCount =>
      _wardens.where((warden) => warden['status'] == 'Inactive').length;

  int get _totalStudents => _wardens.fold<int>(
    0,
    (sum, warden) => sum + (warden['students'] as int? ?? 0),
  );

  // ------------------------------------------------------------
  // SEARCH AND FILTER
  // ------------------------------------------------------------

  List<Map<String, dynamic>> get _filteredWardens {
    return _wardens.where((warden) {
      final String name = (warden['name'] as String).toLowerCase();
      final String phone = (warden['phone'] as String).toLowerCase();
      final String pg = (warden['pg'] as String).toLowerCase();

      final String status = warden['status'] as String;
      final String query = _searchQuery.toLowerCase().trim();

      final bool matchesFilter =
          _selectedFilter == 'All' || status == _selectedFilter;

      final bool matchesSearch =
          name.contains(query) || phone.contains(query) || pg.contains(query);

      return matchesFilter && matchesSearch;
    }).toList();
  }

  // ------------------------------------------------------------
  // ADD WARDEN
  // ------------------------------------------------------------

  Future<void> _openAddWarden() async {
    final Map<String, dynamic>? result =
        await Navigator.push<Map<String, dynamic>>(
          context,
          MaterialPageRoute(
            builder: (_) => AddWardenScreen(pgOptions: _pgOptions),
          ),
        );

    if (result == null || !mounted) return;

    setState(() {
      _wardens.insert(0, result);
      _selectedFilter = 'All';
      _searchQuery = '';
      _searchController.clear();
    });

    _showSuccessDialog(result['name'] as String);
  }

  void _showSuccessDialog(String name) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEAF2FA),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    size: 48,
                    color: AppColors.primaryBlue,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Warden Added Successfully!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '$name has been added to your warden list.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: AppColors.textWhite,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Go to Warden List'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ------------------------------------------------------------
  // ACTIVATE / DEACTIVATE
  // ------------------------------------------------------------

  void _toggleStatus(Map<String, dynamic> warden) {
    setState(() {
      warden['status'] = warden['status'] == 'Active' ? 'Inactive' : 'Active';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${warden['name']} is now ${warden['status']}.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showWardenMenu(Map<String, dynamic> warden) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final bool isActive = warden['status'] == 'Active';

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 20),
                CircleAvatar(
                  radius: 30,
                  backgroundColor: const Color(0xFFEAF2FA),
                  child: Text(
                    _initials(warden['name'] as String),
                    style: const TextStyle(
                      color: AppColors.primaryBlue,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  warden['name'] as String,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  warden['phone'] as String,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 22),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  leading: const Icon(
                    Icons.person_off_outlined,
                    color: AppColors.primaryBlue,
                  ),
                  title: Text(
                    isActive ? 'Deactivate Warden' : 'Activate Warden',
                  ),
                  subtitle: Text(
                    isActive
                        ? 'Mark this warden as inactive'
                        : 'Mark this warden as active',
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _toggleStatus(warden);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _initials(String name) {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return 'W';

    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  // ------------------------------------------------------------
  // SUMMARY CARD
  // ------------------------------------------------------------

  Widget _summaryCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.groups_rounded,
                color: AppColors.primaryBlue,
                size: 23,
              ),
            ),
            const SizedBox(height: 13),
            Text(
              value,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // SEARCH FIELD
  // ------------------------------------------------------------

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },
      style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: 'Search warden, phone or PG...',
        hintStyle: const TextStyle(
          fontSize: 13,
          color: AppColors.textSecondary,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.textSecondary,
        ),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _searchQuery = '';
                  });
                },
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.textSecondary,
                ),
              )
            : null,
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: AppColors.primaryBlue,
            width: 1.4,
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // FILTER CHIPS
  // ------------------------------------------------------------

  Widget _filterChip({required String title, required int count}) {
    final bool selected = _selectedFilter == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = title;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryBlue : AppColors.surface,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: selected ? AppColors.primaryBlue : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.textWhite : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 7),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withAlpha(40)
                    : AppColors.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: selected
                      ? AppColors.textWhite
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // WARDEN CARD
  // ------------------------------------------------------------

  Widget _buildWardenCard(Map<String, dynamic> warden) {
    final String name = warden['name'] as String;
    final String phone = warden['phone'] as String;
    final String pg = warden['pg'] as String;
    final String floor = warden['floor'] as String? ?? 'Not assigned';
    final String status = warden['status'] as String;
    final int students = warden['students'] as int? ?? 0;
    final bool isActive = status == 'Active';

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: const Color(0xFFEAF2FA),
                child: Text(
                  _initials(name),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.phone_outlined,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            phone,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xFFEAF2FA)
                      : AppColors.background,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isActive
                        ? AppColors.primaryBlue
                        : AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              IconButton(
                onPressed: () => _showWardenMenu(warden),
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: _infoItem(
                  icon: Icons.apartment_rounded,
                  title: 'Assigned PG',
                  value: pg,
                ),
              ),
              Container(height: 35, width: 1, color: AppColors.border),
              Expanded(
                child: _infoItem(
                  icon: Icons.people_outline_rounded,
                  title: 'Students',
                  value: '$students students',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.layers_outlined,
                size: 16,
                color: AppColors.primaryBlue,
              ),
              const SizedBox(width: 7),
              Text(
                floor,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primaryBlue),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // EMPTY STATE
  // ------------------------------------------------------------

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 45, horizontal: 20),
      child: Column(
        children: [
          Container(
            height: 78,
            width: 78,
            decoration: const BoxDecoration(
              color: Color(0xFFEAF2FA),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.groups_outlined,
              size: 38,
              color: AppColors.primaryBlue,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            _searchQuery.isNotEmpty
                ? 'No Wardens Found'
                : 'No Wardens Available',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Try another search or add a new warden.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: _openAddWarden,
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Add New Warden'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primaryBlue,
              side: const BorderSide(color: AppColors.primaryBlue),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // MAIN SCREEN
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> wardens = _filteredWardens;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.textWhite,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Row(
          children: [
            Icon(Icons.shield_outlined, size: 24),
            SizedBox(width: 10),
            Text(
              'Warden Management',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _summaryCard(
                    title: 'Total Wardens',
                    value: '${_wardens.length}',
                    icon: Icons.groups_rounded,
                  ),
                  const SizedBox(width: 12),
                  _summaryCard(
                    title: 'Active Wardens',
                    value: '$_activeCount',
                    icon: Icons.verified_user_outlined,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 50,
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _openAddWarden,
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: const Text(
                    'Add New Warden',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: AppColors.textWhite,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              _buildSearchBar(),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _filterChip(title: 'All', count: _wardens.length),
                    const SizedBox(width: 8),
                    _filterChip(title: 'Active', count: _activeCount),
                    const SizedBox(width: 8),
                    _filterChip(title: 'Inactive', count: _inactiveCount),
                  ],
                ),
              ),
              const SizedBox(height: 23),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'All Wardens',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    '${wardens.length} found',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (wardens.isEmpty)
                _buildEmptyState()
              else
                ...wardens.map(_buildWardenCard),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddWarden,
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.textWhite,
        elevation: 3,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add Warden'),
      ),
    );
  }
}
