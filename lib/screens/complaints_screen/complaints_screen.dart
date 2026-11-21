import 'package:flutter/material.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/network/api_service.dart';
import 'package:apna_pg/core/constants/api_config.dart';

class ComplaintsScreen extends StatefulWidget {
  final int pgId;

  const ComplaintsScreen({
    super.key,
    required this.pgId,
  });

  @override
  State<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends State<ComplaintsScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  String _selectedFilter = 'All';

  List<PGComplaint> _complaints = [];

  bool _isLoading = true;
  bool _isUpdating = false;
  String? _errorMessage;

  int _pendingCount = 0;
  int _inProgressCount = 0;
  int _resolvedCount = 0;

  @override
  void initState() {
    super.initState();
    _loadComplaints();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // LOAD COMPLAINTS
  // ------------------------------------------------------------

  Future<void> _loadComplaints() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await ApiService.getAllComplaints(
        pgId: widget.pgId,
      );

      final data = response['data'];

      if (data is! Map) {
        throw Exception('Invalid complaints response');
      }

      final complaintList = data['complaints'];

      if (complaintList is! List) {
        throw Exception('Invalid complaints list');
      }

      final summary = data['summary'];

      final loadedComplaints = complaintList.map((item) {
        return PGComplaint.fromJson(
          Map<String, dynamic>.from(item),
        );
      }).toList();

      if (!mounted) return;

      setState(() {
        _complaints = loadedComplaints;

        _pendingCount =
            int.tryParse('${summary['pending_complaints']}') ?? 0;

        _inProgressCount =
            int.tryParse('${summary['in_progress_complaints']}') ?? 0;

        _resolvedCount =
            int.tryParse('${summary['resolved_complaints']}') ?? 0;

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage =
            e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  // ------------------------------------------------------------
  // FILTERED COMPLAINTS
  // ------------------------------------------------------------

  List<PGComplaint> get _filteredComplaints {
    final query = _searchController.text.trim().toLowerCase();

    return _complaints.where((complaint) {
      final matchesFilter = _selectedFilter == 'All' ||
          complaint.status.label == _selectedFilter;

      final matchesSearch =
          complaint.title.toLowerCase().contains(query) ||
              complaint.description.toLowerCase().contains(query) ||
              complaint.studentName.toLowerCase().contains(query) ||
              complaint.residentPhone.toLowerCase().contains(query) ||
              complaint.category.toLowerCase().contains(query);

      return matchesFilter && matchesSearch;
    }).toList();
  }

  // ------------------------------------------------------------
  // UPDATE COMPLAINT STATUS
  // ------------------------------------------------------------

  Future<void> _updateComplaintStatus({
    required PGComplaint complaint,
    required ComplaintStatus status,
    required String resolutionNote,
  }) async {
    if (_isUpdating) return;

    setState(() {
      _isUpdating = true;
    });

    try {
      await ApiService.updateComplaintStatus(
        pgId: widget.pgId,
        complaintId: int.parse(complaint.id),
        status: status.apiValue,
        resolutionNote: resolutionNote,
      );

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Complaint status updated to ${status.label}.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

      await _loadComplaints();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  // ------------------------------------------------------------
  // STATUS UPDATE DIALOG
  // ------------------------------------------------------------

  Future<void> _showStatusDialog(PGComplaint complaint) async {
    ComplaintStatus selectedStatus = complaint.status;

    final noteController = TextEditingController(
      text: complaint.resolutionNote ?? '',
    );

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final requiresNote =
                selectedStatus == ComplaintStatus.resolved;

            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                'Update Complaint',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Status',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<ComplaintStatus>(
                      value: selectedStatus,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: ComplaintStatus.values.map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Text(status.label),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value == null) return;

                        setDialogState(() {
                          selectedStatus = value;
                        });
                      },
                    ),
                    if (requiresNote) ...[
                      const SizedBox(height: 20),
                      Text(
                        'Resolution Note',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: noteController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText:
                          'Describe how the complaint was resolved',
                          filled: true,
                          fillColor: AppColors.background,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: _isUpdating
                      ? null
                      : () {
                    if (requiresNote &&
                        noteController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Please enter a resolution note.',
                          ),
                        ),
                      );
                      return;
                    }

                    final resolutionNote =
                    noteController.text.trim();

                    Navigator.pop(dialogContext);

                    _updateComplaintStatus(
                      complaint: complaint,
                      status: selectedStatus,
                      resolutionNote: resolutionNote,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Update'),
                ),
              ],
            );
          },
        );
      },
    );

    await Future.delayed(const Duration(milliseconds: 300));
    noteController.dispose();
  }

  // ------------------------------------------------------------
  // COMPLAINT DETAILS
  // ------------------------------------------------------------

  void _showComplaintDetails(PGComplaint complaint) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: EdgeInsets.fromLTRB(
            24,
            12,
            24,
            24 + MediaQuery.of(context).viewInsets.bottom,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: SafeArea(
            top: false,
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
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Complaint Details',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () =>
                            Navigator.pop(sheetContext),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Container(
                        height: 56,
                        width: 56,
                        decoration: BoxDecoration(
                          color: complaint.iconBackground,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          complaint.icon,
                          color: complaint.iconColor,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              complaint.title,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _StatusBadge(status: complaint.status),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _sectionTitle('Description'),
                  const SizedBox(height: 8),
                  Text(
                    complaint.description,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  if (complaint.imageUrls.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    _sectionTitle('Attached Photos'),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 110,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: complaint.imageUrls.length,
                        separatorBuilder: (context, index) =>
                        const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () {
                              showDialog<void>(
                                context: context,
                                builder: (imageContext) {
                                  return Dialog(
                                    backgroundColor: Colors.transparent,
                                    insetPadding:
                                    const EdgeInsets.all(16),
                                    child: Stack(
                                      alignment: Alignment.topRight,
                                      children: [
                                        InteractiveViewer(
                                          child: Image.network(
                                            complaint.imageUrls[index],
                                            fit: BoxFit.contain,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                              return const Center(
                                                child: Icon(
                                                  Icons.broken_image_outlined,
                                                  color: Colors.white,
                                                  size: 50,
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () =>
                                              Navigator.pop(imageContext),
                                          icon: const Icon(
                                            Icons.close,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                complaint.imageUrls[index],
                                width: 130,
                                height: 110,
                                fit: BoxFit.cover,
                                loadingBuilder:
                                    (context, child, progress) {
                                  if (progress == null) return child;

                                  return Container(
                                    width: 130,
                                    height: 110,
                                    color: AppColors.background,
                                    alignment: Alignment.center,
                                    child:
                                    const CircularProgressIndicator(),
                                  );
                                },
                                errorBuilder:
                                    (context, error, stackTrace) {
                                  return Container(
                                    width: 130,
                                    height: 110,
                                    color: AppColors.background,
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.broken_image_outlined,
                                      color: AppColors.textSecondary,
                                      size: 30,
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],

                  const SizedBox(height: 22),
                  _DetailRow(
                    icon: Icons.person_outline_rounded,
                    label: 'Reported by',
                    value: complaint.studentName,
                  ),
                  const SizedBox(height: 14),
                  _DetailRow(
                    icon: Icons.phone_outlined,
                    label: 'Phone',
                    value: complaint.residentPhone,
                  ),
                  const SizedBox(height: 14),
                  _DetailRow(
                    icon: Icons.category_outlined,
                    label: 'Category',
                    value: complaint.category,
                  ),
                  const SizedBox(height: 14),
                  _DetailRow(
                    icon: Icons.flag_outlined,
                    label: 'Priority',
                    value: complaint.priority,
                  ),
                  const SizedBox(height: 14),
                  _DetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Submitted on',
                    value: _formatDate(complaint.date),
                  ),
                  if (complaint.resolutionNote != null &&
                      complaint.resolutionNote!.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFBBF7D0),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                color: Color(0xFF16A34A),
                                size: 19,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Resolution note',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF166534),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            complaint.resolutionNote!,
                            style: const TextStyle(
                              color: Color(0xFF166534),
                              height: 1.5,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 26),
                  if (complaint.status != ComplaintStatus.resolved)
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          _showStatusDialog(complaint);
                        },
                        icon: const Icon(Icons.edit_note_rounded),
                        label: const Text(
                          'Update Complaint Status',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: Color(0xFF16A34A),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'This complaint has been resolved',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF166534),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }

  // ------------------------------------------------------------
  // FILTER MENU
  // ------------------------------------------------------------

  void _showFilterMenu() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filter Complaints',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                ...['All', 'Pending', 'In Progress', 'Resolved']
                    .map((filter) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      filter,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    trailing: _selectedFilter == filter
                        ? Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.primaryBlue,
                    )
                        : null,
                    onTap: () {
                      setState(() {
                        _selectedFilter = filter;
                      });
                      Navigator.pop(sheetContext);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final complaints = _filteredComplaints;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadComplaints,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    // BLUE HEADER
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          MediaQuery.of(context).padding.top + 16,
                          20,
                          28,
                        ),
                        decoration: const BoxDecoration(
                          color: Color(0xFF06498E),
                          borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(28),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () {
                                    Navigator.maybePop(context);
                                  },
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                    minWidth: 40,
                                    minHeight: 40,
                                  ),
                                  icon: const Icon(
                                    Icons.arrow_back_rounded,
                                    color: Colors.white,
                                    size: 25,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: const [
                                      Text(
                                        'Complaints',
                                        style: TextStyle(
                                          fontSize: 25,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                          letterSpacing: -0.4,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'View and manage student complaints',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFFDCEBFA),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: _showFilterMenu,
                                  tooltip: 'Filter complaints',
                                  icon: const Icon(
                                    Icons.filter_list_rounded,
                                    color: Colors.white,
                                    size: 26,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // SUMMARY CARDS
                            Row(
                              children: [
                                Expanded(
                                  child: _SummaryCard(
                                    count: _pendingCount,
                                    label: 'Pending',
                                    color: const Color(0xFFEA580C),
                                    background: const Color(0xFFFFF0E2),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _SummaryCard(
                                    count: _inProgressCount,
                                    label: 'In Progress',
                                    color: const Color(0xFF0284C7),
                                    background: const Color(0xFFE6F4FF),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _SummaryCard(
                                    count: _resolvedCount,
                                    label: 'Resolved',
                                    color: const Color(0xFF16A34A),
                                    background: const Color(0xFFE5F7E8),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // FILTERS AND SEARCH
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          20,
                          22,
                          20,
                          0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: AppColors.border,
                                ),
                              ),
                              child: Row(
                                children: [
                                  _buildFilterTab('All'),
                                  _buildFilterTab('Pending'),
                                  _buildFilterTab('In Progress'),
                                  _buildFilterTab('Resolved'),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),
                            TextField(
                              controller: _searchController,
                              onChanged: (_) => setState(() {}),
                              style: TextStyle(
                                fontSize: 15,
                                color: AppColors.textPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Search complaints...',
                                hintStyle: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 15,
                                ),
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  color: AppColors.textSecondary,
                                  size: 25,
                                ),
                                suffixIcon:
                                _searchController.text.isNotEmpty
                                    ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(
                                    Icons.close_rounded,
                                  ),
                                )
                                    : null,
                                filled: true,
                                fillColor: AppColors.surface,
                                contentPadding:
                                const EdgeInsets.symmetric(
                                  vertical: 18,
                                  horizontal: 16,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: AppColors.border,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: AppColors.border,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: AppColors.primaryBlue,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _selectedFilter == 'All'
                                        ? 'All Complaints'
                                        : '$_selectedFilter Complaints',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${complaints.length} found',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                          ],
                        ),
                      ),
                    ),

                    // LOADING STATE
                    if (_isLoading)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      )

                    // ERROR STATE
                    else if (_errorMessage != null)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _ErrorComplaints(
                          message: _errorMessage!,
                          onRetry: _loadComplaints,
                        ),
                      )

                    // EMPTY STATE
                    else if (complaints.isEmpty)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: _EmptyComplaints(),
                        )

                      // COMPLAINT LIST
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            20,
                            0,
                            20,
                            24,
                          ),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                                  (context, index) {
                                final complaint = complaints[index];

                                return Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: 14,
                                  ),
                                  child: _ComplaintCard(
                                    complaint: complaint,
                                    onTap: () {
                                      _showComplaintDetails(complaint);
                                    },
                                  ),
                                );
                              },
                              childCount: complaints.length,
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTab(String filter) {
    final isSelected = _selectedFilter == filter;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedFilter = filter;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(
            vertical: 12,
            horizontal: 2,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryBlue
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            filter,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight:
              isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected
                  ? Colors.white
                  : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// COMPLAINT STATUS
// ------------------------------------------------------------

enum ComplaintStatus {
  pending,
  inProgress,
  resolved;

  String get label {
    switch (this) {
      case ComplaintStatus.pending:
        return 'Pending';
      case ComplaintStatus.inProgress:
        return 'In Progress';
      case ComplaintStatus.resolved:
        return 'Resolved';
    }
  }

  String get apiValue {
    switch (this) {
      case ComplaintStatus.pending:
        return 'pending';
      case ComplaintStatus.inProgress:
        return 'in_progress';
      case ComplaintStatus.resolved:
        return 'resolved';
    }
  }

  static ComplaintStatus fromApi(String value) {
    switch (value.toLowerCase()) {
      case 'in_progress':
        return ComplaintStatus.inProgress;
      case 'resolved':
        return ComplaintStatus.resolved;
      default:
        return ComplaintStatus.pending;
    }
  }
}

// ------------------------------------------------------------
// COMPLAINT MODEL
// ------------------------------------------------------------

class PGComplaint {
  final String id;
  final String title;
  final String description;
  final String studentName;
  final String residentPhone;
  final String category;
  final String priority;
  final DateTime date;

  final List<String> imageUrls;

  ComplaintStatus status;

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;

  String? resolutionNote;

  PGComplaint({
    required this.id,
    required this.title,
    required this.description,
    required this.studentName,
    required this.residentPhone,
    required this.category,
    required this.priority,
    required this.date,
    required this.status,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.imageUrls,
    this.resolutionNote,
  });

  factory PGComplaint.fromJson(Map<String, dynamic> json) {
    final category = (json['category'] ?? 'other').toString();

    final date = DateTime.tryParse(
      (json['created_at'] ?? '').toString(),
    );

    final iconData = _getCategoryIcon(category);

    final images = (json['images'] as List? ?? [])
        .map((image) {
      final path = image is Map
          ? (image['image_path'] ?? '').toString()
          : image.toString();

      if (path.isEmpty) return '';

      if (path.startsWith('http://') ||
          path.startsWith('https://')) {
        return path;
      }

      final normalizedPath = path.startsWith('/')
          ? path.substring(1)
          : path;

      return '${ApiConfig.baseUrl}$normalizedPath';
    })
        .where((url) => url.isNotEmpty)
        .toList();

    return PGComplaint(
      id: json['complaint_id'].toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      studentName:
      (json['resident_name'] ?? 'Unknown Resident').toString(),
      residentPhone:
      (json['resident_phone'] ?? 'Not available').toString(),
      category: _formatCategory(category),
      priority: _formatPriority(
        (json['priority'] ?? 'medium').toString(),
      ),
      date: date ?? DateTime.now(),
      status: ComplaintStatus.fromApi(
        (json['status'] ?? 'pending').toString(),
      ),
      icon: iconData,
      iconColor: AppColors.primaryBlue,
      iconBackground: const Color(0xFFEFF6FF),
      imageUrls: images,
      resolutionNote: json['resolution_note']?.toString(),
    );
  }
}

// ------------------------------------------------------------
// CATEGORY HELPERS
// ------------------------------------------------------------

IconData _getCategoryIcon(String category) {
  switch (category.toLowerCase()) {
    case 'maintenance':
      return Icons.build_outlined;
    case 'electricity':
      return Icons.electrical_services_outlined;
    case 'water':
      return Icons.water_drop_outlined;
    case 'cleanliness':
      return Icons.cleaning_services_outlined;
    case 'food':
      return Icons.restaurant_outlined;
    default:
      return Icons.report_problem_outlined;
  }
}

String _formatCategory(String category) {
  if (category.isEmpty) return 'Other';

  return category
      .split('_')
      .map((word) => word.isEmpty
      ? ''
      : '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');
}

String _formatPriority(String priority) {
  if (priority.isEmpty) return 'Medium';

  return '${priority[0].toUpperCase()}${priority.substring(1)}';
}

// ------------------------------------------------------------
// COMPLAINT CARD
// ------------------------------------------------------------

class _ComplaintCard extends StatelessWidget {
  final PGComplaint complaint;
  final VoidCallback onTap;

  const _ComplaintCard({
    required this.complaint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A)
                    .withValues(alpha: 0.025),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: complaint.iconBackground,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      complaint.icon,
                      color: complaint.iconColor,
                      size: 29,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          complaint.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          complaint.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.45,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textLight,
                    size: 23,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(
                    Icons.person_outline_rounded,
                    size: 19,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      complaint.studentName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 1,
                    height: 16,
                    color: AppColors.border,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    complaint.priority,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 17,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _formatDate(complaint.date),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  _StatusBadge(status: complaint.status),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// STATUS BADGE
// ------------------------------------------------------------

class _StatusBadge extends StatelessWidget {
  final ComplaintStatus status;

  const _StatusBadge({
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    late final Color foreground;
    late final Color background;

    switch (status) {
      case ComplaintStatus.pending:
        foreground = const Color(0xFFEA580C);
        background = const Color(0xFFFFF0E2);
        break;
      case ComplaintStatus.inProgress:
        foreground = AppColors.primaryBlue;
        background = const Color(0xFFEFF6FF);
        break;
      case ComplaintStatus.resolved:
        foreground = const Color(0xFF16A34A);
        background = const Color(0xFFE5F7E8);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        maxLines: 1,
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// SUMMARY CARD
// ------------------------------------------------------------

class _SummaryCard extends StatelessWidget {
  final int count;
  final String label;
  final Color color;
  final Color background;

  const _SummaryCard({
    required this.count,
    required this.label,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(11),
            ),
            alignment: Alignment.center,
            child: Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 9),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// DETAIL ROW
// ------------------------------------------------------------

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 105,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------
// EMPTY STATE
// ------------------------------------------------------------

class _EmptyComplaints extends StatelessWidget {
  const _EmptyComplaints();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 90,
              width: 90,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Icon(
                Icons.inbox_rounded,
                size: 44,
                color: AppColors.primaryBlue,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No complaints found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'There are no complaints matching your search or selected filter.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// ERROR STATE
// ------------------------------------------------------------

class _ErrorComplaints extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorComplaints({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.red,
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to load complaints',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// DATE FORMATTER
// ------------------------------------------------------------

String _formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}