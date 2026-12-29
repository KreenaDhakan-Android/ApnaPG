import 'package:flutter/material.dart';
import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/network/api_service.dart';

class WardenNoticesScreen extends StatefulWidget {
  final bool canCreateNotice;
  final int pgId;

  const WardenNoticesScreen({
    super.key,
    this.canCreateNotice = true,
    required this.pgId,
  });

  @override
  State<WardenNoticesScreen> createState() => _WardenNoticesScreenState();
}

class _WardenNoticesScreenState extends State<WardenNoticesScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  final List<_Notice> _notices = [];

  bool _isLoading = false;
  bool _isDeleting = false;
  bool _isUpdating = false;
  String? _errorMessage;

  int _totalNotices = 0;

  // Role of the person using this screen
  static const String _viewerRole = 'warden';

  @override
  void initState() {
    super.initState();
    _loadNotices();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_Notice> get _filteredNotices {
    return _notices.where((notice) {
      final query = _searchQuery.toLowerCase();

      return notice.title.toLowerCase().contains(query) ||
          notice.description.toLowerCase().contains(query) ||
          notice.category.toLowerCase().contains(query);
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  String _formatDate(DateTime date) {
    return _formatNoticeDate(date);
  }

  // FETCH NOTICES FROM DATABASE
  Future<void> _loadNotices() async {
    if (widget.pgId <= 0) {
      setState(() {
        _errorMessage = 'Please select a PG first.';
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await ApiService.getNotices(
        pgId: widget.pgId,
      );

      debugPrint('GET NOTICES RESPONSE: $response');

      if (!mounted) return;

      if (response['success'] != true) {
        throw Exception(
          response['message'] ?? 'Failed to load notices',
        );
      }

      final responseData = response['data'];

      if (responseData is! Map<String, dynamic>) {
        throw Exception('Invalid notices response from server.');
      }

      final List<dynamic> noticeList =
      responseData['notices'] is List
          ? responseData['notices']
          : [];

      final loadedNotices = noticeList.map((item) {
        final notice = Map<String, dynamic>.from(item);

        final dateValue = notice['publish_date'] ?? notice['created_at'];

        return _Notice(
          id: int.tryParse(
            notice['notice_id']?.toString() ?? '',
          ) ??
              0,
          title: notice['title']?.toString() ?? '',
          description: notice['description']?.toString() ?? '',
          date: DateTime.tryParse(
            dateValue?.toString() ?? '',
          ) ??
              DateTime.now(),
          icon: Icons.campaign_rounded,
          category: _formatCategory(
            notice['category']?.toString() ?? 'general',
          ),
          senderRole: notice['created_by_role']?.toString() ?? '',
          senderName: notice['created_by_name']?.toString() ?? '',
        );
      }).toList();

      setState(() {
        _notices
          ..clear()
          ..addAll(loadedNotices);

        _totalNotices = int.tryParse(
          responseData['total_notices']?.toString() ?? '',
        ) ??
            loadedNotices.length;

        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceFirst(
          'Exception: ',
          '',
        );
      });
    }
  }

  // "You" / "Owner" / "Warden" label for who posted the notice
  String _postedByLabel(_Notice notice) {
    final role = notice.senderRole.toLowerCase();

    if (role == _viewerRole) return 'You';

    final roleLabel = role == 'owner'
        ? 'Owner'
        : role == 'warden'
        ? 'Warden'
        : 'PG Management';

    return notice.senderName.isNotEmpty
        ? '$roleLabel (${notice.senderName})'
        : roleLabel;
  }

  // Warden can edit/delete only notices posted by a warden (not the owner's)
  bool _canManageNotice(_Notice notice) {
    return widget.canCreateNotice &&
        notice.senderRole.toLowerCase() == _viewerRole;
  }

  String _formatCategory(String category) {
    if (category.isEmpty) return 'General';

    return category[0].toUpperCase() + category.substring(1).toLowerCase();
  }

  // ADD NOTICE
  Future<void> _showAddNoticeDialog() async {
    final noticeDate = DateTime.now();

    final newNotice = await showDialog<_Notice>(
      context: context,
      builder: (dialogContext) {
        return _AddNoticeDialog(
          noticeDate: noticeDate,
        );
      },
    );

    if (!mounted || newNotice == null) {
      return;
    }

    try {
      final response = await ApiService.addNotice(
        pgId: widget.pgId,
        title: newNotice.title,
        description: newNotice.description,
        category: 'general',
        targetAudience: 'all',
        status: 'published',
      );

      if (!mounted) return;

      if (response['success'] != true) {
        throw Exception(
          response['message'] ?? 'Failed to publish notice',
        );
      }

      _searchController.clear();

      setState(() {
        _searchQuery = '';
      });

      await _loadNotices();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notice published successfully'),
          backgroundColor: AppColors.primaryBlue,
          behavior: SnackBarBehavior.floating,
        ),
      );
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
    }
  }

  // EDIT NOTICE
  Future<void> _showEditNoticeDialog(_Notice notice) async {
    final updatedNotice = await showDialog<_Notice>(
      context: context,
      builder: (dialogContext) {
        return _AddNoticeDialog(
          noticeDate: notice.date,
          initialTitle: notice.title,
          initialDescription: notice.description,
          isEditMode: true,
        );
      },
    );

    if (!mounted || updatedNotice == null) {
      return;
    }

    setState(() {
      _isUpdating = true;
    });

    try {
      final response = await ApiService.updateNotice(
        pgId: widget.pgId,
        noticeId: notice.id,
        title: updatedNotice.title,
        description: updatedNotice.description,
      );

      if (!mounted) return;

      if (response['success'] != true) {
        throw Exception(
          response['message'] ?? 'Failed to update notice',
        );
      }

      await _loadNotices();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notice updated successfully'),
          backgroundColor: AppColors.primaryBlue,
          behavior: SnackBarBehavior.floating,
        ),
      );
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

  // DELETE NOTICE
  Future<void> _deleteNotice(_Notice notice) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Delete Notice?',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: const Text(
            'Are you sure you want to delete this notice?',
            style: TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted || shouldDelete != true) {
      return;
    }

    if (notice.id <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid notice ID'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isDeleting = true;
    });

    try {
      final response = await ApiService.deleteNotice(
        pgId: widget.pgId,
        noticeId: notice.id,
      );

      if (!mounted) return;

      if (response['success'] != true) {
        throw Exception(
          response['message'] ?? 'Failed to delete notice',
        );
      }

      await _loadNotices();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notice deleted successfully'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryBlue,
        ),
      );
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
          _isDeleting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final notices = _filteredNotices;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notices',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'View and manage notices for your PG',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        actions: [
          if (widget.canCreateNotice)
            IconButton(
              tooltip: 'Add Notice',
              onPressed: _showAddNoticeDialog,
              icon: const Icon(
                Icons.add_circle_outline_rounded,
              ),
            ),
          const SizedBox(width: 6),
        ],
      ),
      floatingActionButton: widget.canCreateNotice
          ? FloatingActionButton(
        onPressed: _showAddNoticeDialog,
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        tooltip: 'Create New Notice',
        child: const Icon(
          Icons.add_rounded,
          size: 30,
        ),
      )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primaryBlue,
                onRefresh: _loadNotices,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    18,
                    16,
                    24,
                  ),
                  children: [
                    _buildSummaryCard(),
                    const SizedBox(height: 24),
                    _buildSearchField(),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'All Notices',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          '${notices.length} notices',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_isLoading && _notices.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 50,
                        ),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      )
                    else if (_errorMessage != null && _notices.isEmpty)
                      _buildErrorState()
                    else if (notices.isEmpty)
                        _buildEmptyState()
                      else
                        ...notices.map(_buildNoticeCard),
                    if (_isDeleting || _isUpdating)
                      const Padding(
                        padding: EdgeInsets.only(top: 12),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryBlue,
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

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
      decoration: const BoxDecoration(
        color: AppColors.primaryBlue,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 54,
            width: 54,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.campaign_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Stay Informed',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Important updates and announcements',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.campaign_outlined,
              color: AppColors.primaryBlue,
              size: 25,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Notices',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'All announcements in one place',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$_totalNotices',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryBlue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return SizedBox(
      height: 48,
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value.trim();
          });
        },
        decoration: InputDecoration(
          hintText: 'Search notices...',
          hintStyle: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.textSecondary,
            size: 22,
          ),
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: AppColors.border,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: AppColors.border,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: AppColors.primaryBlue,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNoticeCard(_Notice notice) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  notice.icon,
                  color: AppColors.primaryBlue,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notice.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      notice.category,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (_canManageNotice(notice)) ...[
                IconButton(
                  tooltip: 'Edit Notice',
                  visualDensity: VisualDensity.compact,
                  onPressed: _isDeleting || _isUpdating
                      ? null
                      : () => _showEditNoticeDialog(notice),
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.primaryBlue,
                    size: 20,
                  ),
                ),
                IconButton(
                  tooltip: 'Delete Notice',
                  visualDensity: VisualDensity.compact,
                  onPressed: _isDeleting || _isUpdating
                      ? null
                      : () => _deleteNotice(notice),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.red,
                    size: 21,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Text(
            notice.description,
            style: const TextStyle(
              fontSize: 12,
              height: 1.6,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(
            height: 1,
            color: AppColors.border,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Posted ${_formatDate(notice.date)}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              const Icon(
                Icons.person_outline_rounded,
                size: 14,
                color: AppColors.primaryBlue,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Posted by ${_postedByLabel(notice)}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 40,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            height: 64,
            width: 64,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.campaign_outlined,
              size: 32,
              color: AppColors.primaryBlue,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No Notices Found',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty
                ? 'Try searching with a different keyword.'
                : 'There are no notices yet.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 35,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Colors.red,
            size: 38,
          ),
          const SizedBox(height: 12),
          const Text(
            'Unable to Load Notices',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _errorMessage ?? 'Something went wrong.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: _loadNotices,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

String _formatNoticeDate(DateTime date) {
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

  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

/// The dialog owns its controllers and form key, so they are disposed
/// only when the dialog is completely removed from the tree.
class _AddNoticeDialog extends StatefulWidget {
  final DateTime noticeDate;
  final String initialTitle;
  final String initialDescription;
  final bool isEditMode;

  const _AddNoticeDialog({
    required this.noticeDate,
    this.initialTitle = '',
    this.initialDescription = '',
    this.isEditMode = false,
  });

  @override
  State<_AddNoticeDialog> createState() => _AddNoticeDialogState();
}

class _AddNoticeDialogState extends State<_AddNoticeDialog> {
  final TextEditingController _titleController = TextEditingController();

  final TextEditingController _descriptionController =
  TextEditingController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    _titleController.text = widget.initialTitle;
    _descriptionController.text = widget.initialDescription;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration({
    required String hintText,
    required IconData icon,
    bool alignTop = false,
  }) {
    OutlineInputBorder border(
        Color color, [
          double width = 1,
        ]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: color,
          width: width,
        ),
      );
    }

    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 13,
      ),
      prefixIcon: Padding(
        padding: EdgeInsets.only(
          bottom: alignTop ? 52 : 0,
        ),
        child: Icon(
          icon,
          color: AppColors.textSecondary,
          size: 21,
        ),
      ),
      filled: true,
      fillColor: const Color(0xFFF3FAFF),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: border(AppColors.border),
      enabledBorder: border(AppColors.border),
      focusedBorder: border(
        AppColors.primaryBlue,
        1.5,
      ),
      errorBorder: border(Colors.red),
      focusedErrorBorder: border(
        Colors.red,
        1.5,
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 8,
        left: 2,
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 24,
      ),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 440,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ---------- Header ----------
            Container(
              padding: const EdgeInsets.fromLTRB(
                20,
                18,
                8,
                18,
              ),
              color: AppColors.primaryBlue,
              child: Row(
                children: [
                  Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.campaign_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.isEditMode
                              ? 'Edit Notice'
                              : 'Create Notice',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          widget.isEditMode
                              ? 'Update your existing PG notice'
                              : 'Share an update with everyone in your PG',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),

            // ---------- Form ----------
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  20,
                  20,
                  8,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _fieldLabel('Notice Title'),
                      TextFormField(
                        controller: _titleController,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.next,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                        decoration: _fieldDecoration(
                          hintText: 'Enter notice title',
                          icon: Icons.title_rounded,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a notice title';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),
                      _fieldLabel('Notice Description'),
                      TextFormField(
                        controller: _descriptionController,
                        minLines: 4,
                        maxLines: 6,
                        textCapitalization: TextCapitalization.sentences,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.45,
                          color: AppColors.textPrimary,
                        ),
                        decoration: _fieldDecoration(
                          hintText: 'Enter notice details',
                          icon: Icons.description_outlined,
                          alignTop: true,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter notice details';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              height: 38,
                              width: 38,
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: const Icon(
                                Icons.calendar_today_outlined,
                                color: AppColors.primaryBlue,
                                size: 19,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Notice Upload Date',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    _formatNoticeDate(
                                      widget.noticeDate,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.primaryBlue,
                              size: 22,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ---------- Actions ----------
            Padding(
              padding: const EdgeInsets.fromLTRB(
                20,
                12,
                20,
                20,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        side: const BorderSide(
                          color: AppColors.border,
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        final form = _formKey.currentState;

                        if (form == null || !form.validate()) {
                          return;
                        }

                        final title = _titleController.text.trim();

                        final description =
                        _descriptionController.text.trim();

                        Navigator.of(context).pop(
                          _Notice(
                            id: 0,
                            title: title,
                            description: description,
                            date: widget.noticeDate,
                            icon: Icons.campaign_rounded,
                            category: 'General',
                          ),
                        );
                      },
                      icon: Icon(
                        widget.isEditMode
                            ? Icons.save_rounded
                            : Icons.send_rounded,
                        size: 18,
                      ),
                      label: Text(
                        widget.isEditMode
                            ? 'Save Changes'
                            : 'Publish Notice',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Notice {
  final int id;
  final String title;
  final String description;
  final DateTime date;
  final IconData icon;
  final String category;
  final String senderRole;
  final String senderName;

  const _Notice({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.icon,
    required this.category,
    this.senderRole = '',
    this.senderName = '',
  });
}