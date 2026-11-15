
import 'package:flutter/material.dart';

import 'package:apna_pg/core/network/api_service.dart';
import 'resident_complaint_screen.dart';

class MyComplaintsScreen extends StatefulWidget {
  final int pgId;

  const MyComplaintsScreen({
    super.key,
    required this.pgId,
  });

  @override
  State<MyComplaintsScreen> createState() => _MyComplaintsScreenState();
}

class _MyComplaintsScreenState extends State<MyComplaintsScreen> {
  bool _isLoading = true;
  String? _error;
  String _selectedFilter = 'All';

  List<Map<String, dynamic>> _complaints = [];

  final Color primaryBlue = const Color(0xFF06498E);
  final Color backgroundColor = const Color(0xFFF5F9FF);

  @override
  void initState() {
    super.initState();
    _loadComplaints();
  }

  Future<void> _loadComplaints() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await ApiService.getMyComplaints(
        pgId: widget.pgId,
      );

      final data = response['data'];

      if (data is! Map) {
        throw Exception('Invalid complaints response');
      }

      final complaintsData = data['complaints'];

      if (complaintsData is! List) {
        throw Exception('Complaints list not found');
      }

      final complaints = complaintsData.map((item) {
        return Map<String, dynamic>.from(item as Map);
      }).toList();

      if (!mounted) return;

      setState(() {
        _complaints = complaints;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _filteredComplaints {
    if (_selectedFilter == 'All') {
      return _complaints;
    }

    final selectedStatus = _selectedFilter == 'In Progress'
        ? 'in_progress'
        : _selectedFilter.toLowerCase();

    return _complaints.where((complaint) {
      return (complaint['status'] ?? '').toString().toLowerCase() ==
          selectedStatus;
    }).toList();
  }

  int _countByStatus(String status) {
    if (status == 'All') return _complaints.length;

    final value = status == 'In Progress'
        ? 'in_progress'
        : status.toLowerCase();

    return _complaints.where((complaint) {
      return (complaint['status'] ?? '').toString().toLowerCase() ==
          value;
    }).length;
  }

  String _formatStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending';
      case 'in_progress':
        return 'In Progress';
      case 'resolved':
        return 'Resolved';
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'in_progress':
        return Colors.blue;
      case 'resolved':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return 'Date unavailable';
    }

    final date = DateTime.tryParse(value.toString());

    if (date == null) return value.toString();

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  void _showComplaintDetails(Map<String, dynamic> complaint) {
    final status = (complaint['status'] ?? '').toString();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            24,
            20,
            24 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                Text(
                  complaint['title']?.toString() ?? 'Complaint',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A5F),
                  ),
                ),
                const SizedBox(height: 12),

                _detailRow(
                  'Status',
                  _formatStatus(status),
                  valueColor: _statusColor(status),
                ),
                _detailRow(
                  'Category',
                  complaint['category']?.toString() ?? '-',
                ),
                _detailRow(
                  'Priority',
                  complaint['priority']?.toString() ?? '-',
                ),
                _detailRow(
                  'Submitted',
                  _formatDate(complaint['created_at']),
                ),

                const SizedBox(height: 18),
                const Text(
                  'Description',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A5F),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  complaint['description']?.toString() ??
                      'No description available',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF64748B),
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Owner Response',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A5F),
                  ),
                ),
                const SizedBox(height: 8),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3FAFF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFE0ECF8),
                    ),
                  ),
                  child: Text(
                    (complaint['resolution_note'] ?? '')
                        .toString()
                        .trim()
                        .isEmpty
                        ? 'No response from the owner yet.'
                        : complaint['resolution_note'].toString(),
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF64748B),
                      height: 1.5,
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(
      String title,
      String value, {
        Color? valueColor,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: valueColor ?? const Color(0xFF1E3A5F),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilter(String label) {
    final selected = _selectedFilter == label;

    return ChoiceChip(
      label: Text('$label (${_countByStatus(label)})'),
      selected: selected,
      onSelected: (_) {
        setState(() {
          _selectedFilter = label;
        });
      },
      selectedColor: primaryBlue,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? Colors.white : primaryBlue,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(
        color: selected ? primaryBlue : const Color(0xFFD8E5F3),
      ),
    );
  }

  Widget _buildComplaintCard(Map<String, dynamic> complaint) {
    final status = (complaint['status'] ?? '').toString();
    final priority = (complaint['priority'] ?? '').toString();

    return InkWell(
      onTap: () => _showComplaintDetails(complaint),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFE5EDF6),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    complaint['title']?.toString() ?? 'Complaint',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A5F),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor(status).withOpacity(0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _formatStatus(status),
                    style: TextStyle(
                      color: _statusColor(status),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            Text(
              complaint['description']?.toString() ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 13,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(
                  Icons.category_outlined,
                  size: 15,
                  color: Color(0xFF64748B),
                ),
                const SizedBox(width: 5),
                Text(
                  complaint['category']?.toString() ?? '-',
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 14),
                const Icon(
                  Icons.flag_outlined,
                  size: 15,
                  color: Color(0xFF64748B),
                ),
                const SizedBox(width: 5),
                Text(
                  priority.isEmpty ? '-' : priority,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                Text(
                  _formatDate(complaint['created_at']),
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Align(
              alignment: Alignment.centerRight,
              child: Text(
                'View Details →',
                style: TextStyle(
                  color: Color(0xFF06498E),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'My Complaints',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: primaryBlue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ResidentComplaintScreen(
                pgId: widget.pgId,
              ),
            ),
          );

          if (mounted) {
            _loadComplaints();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Raise Complaint'),
      ),
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : _error != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 42,
              ),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadComplaints,
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      )
          : RefreshIndicator(
        onRefresh: _loadComplaints,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            16,
            18,
            16,
            100,
          ),
          children: [
            const Text(
              'Track your complaints',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A5F),
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Check the latest status and owner response.',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 18),

            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                _buildFilter('All'),
                _buildFilter('Pending'),
                _buildFilter('In Progress'),
                _buildFilter('Resolved'),
              ],
            ),

            const SizedBox(height: 18),

            if (_filteredComplaints.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 65),
                child: Column(
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 55,
                      color: Colors.blueGrey.shade200,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No complaints found',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E3A5F),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Your submitted complaints will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              )
            else
              ..._filteredComplaints.map(_buildComplaintCard),
          ],
        ),
      ),
    );
  }
}
