import 'package:flutter/material.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/models/pg_notice.dart';
import 'package:apna_pg/services/notice_data_service.dart';

class WardenNoticesScreen extends StatefulWidget {
  const WardenNoticesScreen({super.key});

  @override
  State<WardenNoticesScreen> createState() =>
      _WardenNoticesScreenState();
}

class _WardenNoticesScreenState
    extends State<WardenNoticesScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  // Replace this with the actual logged-in warden ID.
  final String _wardenId = 'warden_1';

  String _selectedFilter = 'All';

  List<PGNotice> get _filteredNotices {
    List<PGNotice> result = NoticeDataService.notices;

    if (_selectedFilter == 'Active') {
      result = result.where((notice) => !notice.isExpired).toList();
    } else if (_selectedFilter == 'Expired') {
      result = result.where((notice) => notice.isExpired).toList();
    }

    final query = _searchController.text.toLowerCase().trim();

    if (query.isNotEmpty) {
      result = result.where((notice) {
        return notice.title.toLowerCase().contains(query) ||
            notice.description.toLowerCase().contains(query);
      }).toList();
    }

    return result;
  }

  int get _activeCount =>
      NoticeDataService.notices.where((n) => !n.isExpired).length;

  int get _expiredCount =>
      NoticeDataService.notices.where((n) => n.isExpired).length;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummaryCards(),

                    const SizedBox(height: 22),

                    _buildSearchBar(),

                    const SizedBox(height: 18),

                    _buildFilters(),

                    const SizedBox(height: 18),

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'All Notices',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkTextBlue,
                          ),
                        ),
                        Text(
                          '${_filteredNotices.length} notices',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    _buildNoticeList(),

                    const SizedBox(height: 90),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openNoticeForm(),
        backgroundColor: AppColors.primaryBlue,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Create Notice',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // HEADER

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF06498E),
            Color(0xFF075099),
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(26),
          bottomRight: Radius.circular(26),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.white,
              size: 20,
            ),
          ),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Notices & Announcements',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Keep residents informed',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const Icon(
            Icons.campaign_rounded,
            color: Colors.white,
            size: 30,
          ),
        ],
      ),
    );
  }

  // SUMMARY CARDS

  Widget _buildSummaryCards() {
    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            'Total',
            NoticeDataService.notices.length.toString(),
            Icons.notifications_active_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(
            'Active',
            _activeCount.toString(),
            Icons.check_circle_outline,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(
            'Expired',
            _expiredCount.toString(),
            Icons.history,
          ),
        ),
      ],
    );
  }

  Widget _summaryCard(
      String title,
      String value,
      IconData icon,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 17,
        horizontal: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: AppColors.primaryBlue,
            size: 23,
          ),
          const SizedBox(height: 9),
          Text(
            value,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: AppColors.darkTextBlue,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // SEARCH BAR

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Search notices...',
        prefixIcon: const Icon(
          Icons.search,
          color: AppColors.primaryBlue,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: AppColors.primaryBlue,
          ),
        ),
      ),
    );
  }

  // FILTERS

  Widget _buildFilters() {
    final filters = ['All', 'Active', 'Expired'];

    return Row(
      children: filters.map((filter) {
        final selected = _selectedFilter == filter;

        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _selectedFilter = filter;
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primaryBlue
                    : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected
                      ? AppColors.primaryBlue
                      : AppColors.border,
                ),
              ),
              child: Center(
                child: Text(
                  filter,
                  style: TextStyle(
                    color: selected
                        ? Colors.white
                        : AppColors.darkTextBlue,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // NOTICE LIST

  Widget _buildNoticeList() {
    final notices = _filteredNotices;

    if (notices.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          vertical: 45,
          horizontal: 20,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(
              Icons.campaign_outlined,
              size: 55,
              color: AppColors.primaryBlue.withOpacity(0.5),
            ),
            const SizedBox(height: 13),
            const Text(
              'No Notices Found',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: AppColors.darkTextBlue,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Create a notice to share announcements with residents.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: notices.map((notice) {
        return _noticeCard(notice);
      }).toList(),
    );
  }

  Widget _noticeCard(PGNotice notice) {
    final isMine = notice.createdBy == _wardenId;

    return GestureDetector(
      onTap: () => _showNoticeDetails(notice),
      child: Container(
        margin: const EdgeInsets.only(bottom: 13),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF3FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _categoryIcon(notice.category),
                    color: AppColors.primaryBlue,
                    size: 22,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        notice.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppColors.darkTextBlue,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _categoryName(notice.category),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      _openNoticeForm(notice: notice);
                    } else if (value == 'delete') {
                      _confirmDelete(notice);
                    }
                  },
                  itemBuilder: (context) {
                    if (!isMine) {
                      return [
                        const PopupMenuItem(
                          enabled: false,
                          child: Text('View only'),
                        ),
                      ];
                    }

                    return [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 19),
                            SizedBox(width: 10),
                            Text('Edit Notice'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                              size: 19,
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Delete Notice',
                              style: TextStyle(color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                    ];
                  },
                ),
              ],
            ),

            const SizedBox(height: 13),

            Text(
              notice.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  _formatDate(notice.createdAt),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),

                const Spacer(),

                _statusChip(notice),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(PGNotice notice) {
    final expired = notice.isExpired;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: expired
            ? const Color(0xFFFFEEEE)
            : const Color(0xFFE8F7EE),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        expired ? 'Expired' : 'Active',
        style: TextStyle(
          color: expired
              ? Colors.red
              : Colors.green.shade700,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // CREATE / EDIT NOTICE

  void _openNoticeForm({PGNotice? notice}) {
    final isEditing = notice != null;

    if (isEditing && notice.createdBy != _wardenId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You can only edit your own notices.'),
        ),
      );
      return;
    }

    final titleController = TextEditingController(
      text: notice?.title ?? '',
    );

    final descriptionController = TextEditingController(
      text: notice?.description ?? '',
    );

    NoticeCategory selectedCategory =
        notice?.category ?? NoticeCategory.general;

    DateTime? expiryDate = notice?.expiryDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.88,
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 22,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(25),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 45,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    Text(
                      isEditing ? 'Edit Notice' : 'Create New Notice',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkTextBlue,
                      ),
                    ),

                    const SizedBox(height: 22),

                    _fieldLabel('Notice Title'),

                    TextField(
                      controller: titleController,
                      decoration: _inputDecoration(
                        'Enter notice title',
                      ),
                    ),

                    const SizedBox(height: 18),

                    _fieldLabel('Description'),

                    TextField(
                      controller: descriptionController,
                      maxLines: 5,
                      decoration: _inputDecoration(
                        'Write your announcement...',
                      ),
                    ),

                    const SizedBox(height: 18),

                    _fieldLabel('Notice Category'),

                    DropdownButtonFormField<NoticeCategory>(
                      value: selectedCategory,
                      decoration: _inputDecoration('Select category'),
                      items: NoticeCategory.values.map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Text(_categoryName(category)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setSheetState(() {
                            selectedCategory = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 18),

                    _fieldLabel('Expiry Date (Optional)'),

                    InkWell(
                      onTap: () async {
                        final selected = await showDatePicker(
                          context: context,
                          initialDate: expiryDate ??
                              DateTime.now().add(
                                const Duration(days: 7),
                              ),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2100),
                        );

                        if (selected != null) {
                          setSheetState(() {
                            expiryDate = selected;
                          });
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3FAFF),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: AppColors.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_month_outlined,
                              color: AppColors.primaryBlue,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                expiryDate == null
                                    ? 'Select expiry date'
                                    : _formatDate(expiryDate!),
                                style: const TextStyle(
                                  color: AppColors.darkTextBlue,
                                ),
                              ),
                            ),
                            if (expiryDate != null)
                              GestureDetector(
                                onTap: () {
                                  setSheetState(() {
                                    expiryDate = null;
                                  });
                                },
                                child: const Icon(
                                  Icons.close,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          final title = titleController.text.trim();
                          final description =
                          descriptionController.text.trim();

                          if (title.isEmpty ||
                              description.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Please enter title and description.',
                                ),
                              ),
                            );
                            return;
                          }

                          if (isEditing) {
                            NoticeDataService.updateNotice(
                              noticeId: notice!.id,
                              wardenId: _wardenId,
                              title: title,
                              description: description,
                              category: selectedCategory,
                              expiryDate: expiryDate,
                            );
                          } else {
                            NoticeDataService.addNotice(
                              PGNotice(
                                id: DateTime.now()
                                    .microsecondsSinceEpoch
                                    .toString(),
                                title: title,
                                description: description,
                                category: selectedCategory,
                                createdAt: DateTime.now(),
                                expiryDate: expiryDate,
                                createdBy: _wardenId,
                              ),
                            );
                          }

                          Navigator.pop(sheetContext);

                          setState(() {});

                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isEditing
                                    ? 'Notice updated successfully!'
                                    : 'Notice published successfully!',
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          isEditing ? 'Update Notice' : 'Publish Notice',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      titleController.dispose();
      descriptionController.dispose();
    });
  }

  // NOTICE DETAILS

  void _showNoticeDetails(PGNotice notice) {
    final isMine = notice.createdBy == _wardenId;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.all(22),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(25),
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 45,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  Text(
                    notice.title,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkTextBlue,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      _statusChip(notice),
                      const SizedBox(width: 9),
                      Text(
                        _categoryName(notice.category),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkTextBlue,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    notice.description,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 20),

                  _detailRow(
                    Icons.calendar_today_outlined,
                    'Created on',
                    _formatDate(notice.createdAt),
                  ),

                  const SizedBox(height: 12),

                  _detailRow(
                    Icons.event_outlined,
                    'Expiry date',
                    notice.expiryDate == null
                        ? 'No expiry date'
                        : _formatDate(notice.expiryDate!),
                  ),

                  const SizedBox(height: 25),

                  if (isMine)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(sheetContext);
                              _openNoticeForm(notice: notice);
                            },
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Edit'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primaryBlue,
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(sheetContext);
                              _confirmDelete(notice);
                            },
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Delete'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // DELETE CONFIRMATION

  void _confirmDelete(PGNotice notice) {
    if (notice.createdBy != _wardenId) return;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text('Delete Notice?'),
          content: const Text(
            'Are you sure you want to delete this notice?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                NoticeDataService.deleteNotice(
                  noticeId: notice.id,
                  wardenId: _wardenId,
                );

                Navigator.pop(dialogContext);

                setState(() {});

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Notice deleted successfully!'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  // REUSABLE WIDGETS

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.darkTextBlue,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF3FAFF),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 15,
      ),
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
        ),
      ),
    );
  }

  Widget _detailRow(
      IconData icon,
      String title,
      String value,
      ) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.primaryBlue,
          size: 19,
        ),
        const SizedBox(width: 10),
        Text(
          '$title: ',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.darkTextBlue,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  // HELPERS

  String _categoryName(NoticeCategory category) {
    switch (category) {
      case NoticeCategory.general:
        return 'General Announcement';
      case NoticeCategory.maintenance:
        return 'Maintenance';
      case NoticeCategory.payment:
        return 'Payment Reminder';
      case NoticeCategory.rules:
        return 'Rules & Regulations';
      case NoticeCategory.events:
        return 'Events';
      case NoticeCategory.emergency:
        return 'Emergency';
    }
  }

  IconData _categoryIcon(NoticeCategory category) {
    switch (category) {
      case NoticeCategory.general:
        return Icons.campaign_outlined;
      case NoticeCategory.maintenance:
        return Icons.build_outlined;
      case NoticeCategory.payment:
        return Icons.payments_outlined;
      case NoticeCategory.rules:
        return Icons.gavel_outlined;
      case NoticeCategory.events:
        return Icons.event_outlined;
      case NoticeCategory.emergency:
        return Icons.warning_amber_rounded;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}