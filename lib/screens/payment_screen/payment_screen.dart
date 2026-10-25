import 'dart:io';

import 'package:flutter/material.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/services/resident_data_service.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selectedFilter = 'All';

  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  // MONTH CURRENTLY SHOWN (FORMAT: yyyy-MM). RENT IS TRACKED PER MONTH.
  String _selectedMonth = _monthKey(DateTime.now());

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  final List<String> _paymentMethods = [
    'Cash',
    'UPI',
    'Bank Transfer',
    'Card',
    'Other',
  ];

  // MONTH HELPERS
  static String _monthKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}';
  }

  String _monthLabel(String key) {
    final List<String> parts = key.split('-');
    final int year = int.parse(parts[0]);
    final int month = int.parse(parts[1]);

    return '${_monthNames[month - 1]} $year';
  }

  void _shiftMonth(int delta) {
    final List<String> parts = _selectedMonth.split('-');
    final int year = int.parse(parts[0]);
    final int month = int.parse(parts[1]);

    final String newKey = _monthKey(DateTime(year, month + delta));

    // DO NOT ALLOW FUTURE MONTHS.
    if (newKey.compareTo(_monthKey(DateTime.now())) > 0) return;

    setState(() {
      _selectedMonth = newKey;
    });
  }

  // MONTH (yyyy-MM) IN WHICH THE RESIDENT JOINED THE PG
  String? _joinedMonth(Map<String, dynamic> resident) {
    const List<String> joinKeys = [
      'joiningDate',
      'joinDate',
      'joinedOn',
      'joinedDate',
      'dateOfJoining',
      'checkInDate',
      'admissionDate',
      'createdAt',
      'addedOn',
      'paymentStartMonth',
    ];

    for (final String key in joinKeys) {
      final dynamic value = resident[key];

      if (value == null) continue;

      if (value is DateTime) {
        return _monthKey(value);
      }

      final String text = value.toString().trim();

      if (text.isEmpty) continue;

      // ALREADY IN yyyy-MM FORMAT.
      if (RegExp(r'^\d{4}-\d{2}$').hasMatch(text)) {
        return text;
      }

      // ISO FORMAT (yyyy-MM-dd OR FULL TIMESTAMP).
      final DateTime? isoDate = DateTime.tryParse(text);

      if (isoDate != null) {
        return _monthKey(isoDate);
      }

      // dd/MM/yyyy, dd-MM-yyyy OR yyyy/MM/dd.
      final List<String> parts = text.split(RegExp(r'[/\-.]'));

      if (parts.length == 3) {
        final int? first = int.tryParse(parts[0].trim());
        final int? second = int.tryParse(parts[1].trim());
        final int? third = int.tryParse(parts[2].trim());

        if (first != null && second != null && third != null) {
          final int year = parts[0].trim().length == 4 ? first : third;
          final int month = second;

          if (month >= 1 && month <= 12) {
            return _monthKey(DateTime(year, month));
          }
        }
      }
    }

    return null;
  }

  // SHOW THE RESIDENT ONLY FROM THE MONTH THEY JOINED
  bool _isResidentInMonth(Map<String, dynamic> resident, String monthKey) {
    String? joinedMonth = _joinedMonth(resident);

    // NO JOINING DATE SAVED: START FROM THE MONTH THE RESIDENT IS FIRST SEEN.
    if (joinedMonth == null) {
      joinedMonth = _monthKey(DateTime.now());
      resident['paymentStartMonth'] = joinedMonth;
    }

    return monthKey.compareTo(joinedMonth) >= 0;
  }

  // RENT PAID FOR A PARTICULAR MONTH
  int _readRentPaid(Map<String, dynamic> resident, String monthKey) {
    final dynamic byMonth = resident['rentPaidByMonth'];

    if (byMonth is Map && byMonth.isNotEmpty) {
      return _readAmount(Map<String, dynamic>.from(byMonth), [monthKey]);
    }

    // OLD RECORDS (BEFORE MONTHLY TRACKING) COUNT FOR THE CURRENT MONTH ONLY.
    if (monthKey != _monthKey(DateTime.now())) return 0;

    return _readAmount(resident, ['rentPaid', 'paidRent', 'paidAmount']);
  }

  // RESIDENT PAYMENT DATA
  List<Map<String, dynamic>> get _residents {
    return ResidentDataService.residents
        .asMap()
        .entries
        .where((entry) => _isResidentInMonth(entry.value, _selectedMonth))
        .map((entry) {
      final int index = entry.key;
      final Map<String, dynamic> resident = entry.value;

      final int rent = _readAmount(resident, [
        'rent',
        'monthlyRent',
        'rentAmount',
      ]);

      final int deposit = _readAmount(resident, ['deposit', 'depositAmount']);

      final int rentPaid = _readRentPaid(resident, _selectedMonth);

      final int depositPaid = _readAmount(resident, [
        'depositPaid',
        'paidDeposit',
      ]);

      final bool hasPaymentFields = rent > 0 || deposit > 0;

      final int totalAmount = rent + deposit;
      final int totalPaid = rentPaid + depositPaid;

      final int dueAmount = totalAmount > totalPaid
          ? totalAmount - totalPaid
          : 0;

      final String status = hasPaymentFields
          ? (dueAmount == 0
          ? 'Paid'
          : totalPaid > 0
          ? 'Partial'
          : 'Unpaid')
          : ((resident['status'] ?? 'Unpaid').toString() == 'Paid'
          ? 'Paid'
          : 'Unpaid');

      final int displayAmount = hasPaymentFields
          ? dueAmount
          : _readAmount(resident, ['amount']);

      return <String, dynamic>{
        ...resident,
        '_residentIndex': index,
        'name': (resident['name'] ?? '').toString(),
        'room': (resident['room'] ?? 'Room not assigned').toString(),
        'amount': displayAmount,
        'totalAmount': hasPaymentFields
            ? totalAmount
            : _readAmount(resident, ['amount']),
        'paidAmount': hasPaymentFields
            ? totalPaid
            : (status == 'Paid' ? _readAmount(resident, ['amount']) : 0),
        'dueAmount': hasPaymentFields
            ? dueAmount
            : (status == 'Paid' ? 0 : _readAmount(resident, ['amount'])),
        'rent': rent,
        'rentPaid': rentPaid,
        'deposit': deposit,
        'depositPaid': depositPaid,
        'status': status,
        'date': (resident['paymentDate'] ??
            resident['paidDate'] ??
            resident['date'] ??
            '')
            .toString(),
        'initial': (resident['name'] ?? '').toString().isNotEmpty
            ? resident['name'].toString()[0].toUpperCase()
            : '?',
      };
    }).toList();
  }

  // READ AMOUNT SAFELY
  int _readAmount(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final value = data[key];

      if (value is num) {
        return value.toInt();
      }

      if (value != null) {
        final parsed = int.tryParse(
          value.toString().replaceAll(',', '').replaceAll('₹', '').trim(),
        );

        if (parsed != null) {
          return parsed;
        }
      }
    }

    return 0;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // GET THE ORIGINAL RESIDENT RECORD
  Map<String, dynamic>? _getResident(Map<String, dynamic> residentData) {
    final int? residentIndex = residentData['_residentIndex'] as int?;

    if (residentIndex == null ||
        residentIndex < 0 ||
        residentIndex >= ResidentDataService.residents.length) {
      return null;
    }

    return ResidentDataService.residents[residentIndex];
  }

  // CALCULATE PAYMENT DETAILS
  Map<String, int> _getPaymentAmounts(Map<String, dynamic> resident) {
    final int rent = _readAmount(resident, [
      'rent',
      'monthlyRent',
      'rentAmount',
    ]);

    final int deposit = _readAmount(resident, ['deposit', 'depositAmount']);

    final int rentPaid = _readRentPaid(resident, _selectedMonth);

    final int depositPaid = _readAmount(resident, [
      'depositPaid',
      'paidDeposit',
    ]);

    final int total = rent + deposit;
    final int totalPaid = rentPaid + depositPaid;
    final int pending = total > totalPaid ? total - totalPaid : 0;

    return {
      'rent': rent,
      'rentPaid': rentPaid,
      'rentDue': rent > rentPaid ? rent - rentPaid : 0,
      'deposit': deposit,
      'depositPaid': depositPaid,
      'depositDue': deposit > depositPaid ? deposit - depositPaid : 0,
      'total': total,
      'totalPaid': totalPaid,
      'pending': pending,
    };
  }

  // CURRENT DATE
  String _currentDate() {
    final DateTime now = DateTime.now();

    return '${now.day.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/'
        '${now.year}';
  }

  // ---------------------------------------------------------------------------
  // DIALOG HELPERS (USED BY BOTH DIALOGS)
  // ---------------------------------------------------------------------------

  // CIRCULAR AVATAR (PHOTO OR INITIAL) FOR THE DIALOG HEADERS
  Widget _dialogAvatar(Map<String, dynamic> resident, {double size = 52}) {
    final String name = (resident['name'] ?? '').toString();
    final String initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    final String photoPath = (resident['photoPath'] ?? '').toString();

    Widget initialWidget() {
      return Center(
        child: Text(
          initial,
          style: TextStyle(
            fontSize: size * 0.4,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryBlue,
          ),
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.white.withOpacity(0.55),
          width: 2,
        ),
      ),
      child: ClipOval(
        child: photoPath.isNotEmpty
            ? Image.file(
          File(photoPath),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => initialWidget(),
        )
            : initialWidget(),
      ),
    );
  }

  // GRADIENT HEADER SHARED BY BOTH DIALOGS
  Widget _dialogHeader({
    required Map<String, dynamic> resident,
    required String title,
    required String subtitle,
    required VoidCallback onClose,
    Widget? bottom,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 8, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryBlue,
            AppColors.primaryBlue.withOpacity(0.78),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            top: -40,
            child: Container(
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white.withOpacity(0.10),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _dialogAvatar(resident),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(
                              Icons.meeting_room_outlined,
                              size: 14,
                              color: AppColors.white.withOpacity(0.85),
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.white.withOpacity(0.85),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onClose,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.white.withOpacity(0.18),
                    ),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
              ),
              if (bottom != null) ...[
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: bottom,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // SMALL PILL USED IN THE DIALOG HEADERS
  Widget _headerPill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.white),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }

  // SMALL LABEL + VALUE COLUMN INSIDE THE SECTION CARDS
  Widget _miniStat(String label, String value, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // RENT / DEPOSIT SECTION CARD USED IN THE DETAILS DIALOG
  Widget _paymentSectionCard({
    required String title,
    required IconData icon,
    required int total,
    required int received,
    required int pending,
  }) {
    final bool isDone = total > 0 && pending == 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: AppColors.primaryBlue),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (isDone)
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7F7EF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 12,
                        color: Colors.green,
                      ),
                      SizedBox(width: 3),
                      Text(
                        'Cleared',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _miniStat('Total', _formatAmount(total), AppColors.textPrimary),
              _miniStat('Received', _formatAmount(received), Colors.green),
              _miniStat(
                'Pending',
                _formatAmount(pending),
                pending > 0 ? Colors.redAccent : Colors.green,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // INPUT DECORATION SHARED BY THE RECORD PAYMENT FIELDS
  InputDecoration _dialogInputDecoration({
    required String hint,
    required IconData icon,
    String? helper,
  }) {
    return InputDecoration(
      hintText: hint,
      helperText: helper,
      helperMaxLines: 2,
      hintStyle: const TextStyle(fontSize: 13, color: AppColors.textLight),
      prefixIcon: Icon(icon, color: AppColors.primaryBlue, size: 20),
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.6),
      ),
    );
  }

  // SMALL SECTION LABEL INSIDE THE RECORD PAYMENT DIALOG
  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  // ICON FOR EACH PAYMENT METHOD
  IconData _methodIcon(String method) {
    switch (method) {
      case 'Cash':
        return Icons.payments_outlined;
      case 'UPI':
        return Icons.qr_code_2_rounded;
      case 'Bank Transfer':
        return Icons.account_balance_outlined;
      case 'Card':
        return Icons.credit_card_rounded;
      default:
        return Icons.more_horiz_rounded;
    }
  }

  // RENT / DEPOSIT SELECTABLE TILE IN THE RECORD PAYMENT DIALOG
  Widget _paymentTypeTile({
    required String title,
    required String due,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primaryBlue.withOpacity(0.08)
                : AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.primaryBlue : AppColors.border,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primaryBlue
                      : AppColors.primaryBlue.withOpacity(0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 17,
                  color: selected ? AppColors.white : AppColors.primaryBlue,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: selected
                            ? AppColors.primaryBlue
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Due $due',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textSecondary,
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
  }

  // SHOW RESIDENT PAYMENT DETAILS WHEN THE CARD IS TAPPED
  Future<void> _showPaymentDetails(Map<String, dynamic> residentData) async {
    final Map<String, dynamic>? resident = _getResident(residentData);

    if (resident == null || !mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final Map<String, int> currentAmounts =
            _getPaymentAmounts(resident);

            final int rent = currentAmounts['rent']!;
            final int rentPaid = currentAmounts['rentPaid']!;
            final int deposit = currentAmounts['deposit']!;
            final int depositPaid = currentAmounts['depositPaid']!;
            final int total = currentAmounts['total']!;
            final int totalPaid = currentAmounts['totalPaid']!;
            final int pending = currentAmounts['pending']!;

            final String status = pending == 0
                ? 'Paid'
                : totalPaid > 0
                ? 'Partial'
                : 'Unpaid';

            final Color statusColor = status == 'Paid'
                ? Colors.green
                : status == 'Partial'
                ? Colors.orange
                : Colors.redAccent;

            final IconData statusIcon = status == 'Paid'
                ? Icons.check_circle_rounded
                : status == 'Partial'
                ? Icons.timelapse_rounded
                : Icons.error_outline_rounded;

            return Dialog(
              backgroundColor: AppColors.white,
              clipBehavior: Clip.antiAlias,
              insetPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _dialogHeader(
                      resident: resident,
                      title: (resident['name'] ?? 'Resident').toString(),
                      subtitle:
                      (resident['room'] ?? 'Room not assigned').toString(),
                      onClose: () => Navigator.pop(dialogContext),
                      bottom: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _headerPill(
                            Icons.calendar_month_rounded,
                            _monthLabel(_selectedMonth),
                          ),
                          _headerPill(statusIcon, status),
                        ],
                      ),
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // TOTAL PENDING CARD
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.07),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: statusColor.withOpacity(0.22),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'TOTAL PENDING · ${_monthLabel(_selectedMonth).toUpperCase()}',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.8,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _formatAmount(pending),
                                    style: TextStyle(
                                      fontSize: 30,
                                      fontWeight: FontWeight.w900,
                                      color: statusColor,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Received ${_formatAmount(totalPaid)}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),

                            // RENT SECTION
                            _paymentSectionCard(
                              title: 'Monthly rent',
                              icon: Icons.home_outlined,
                              total: rent,
                              received: rentPaid,
                              pending: currentAmounts['rentDue']!,
                            ),
                            const SizedBox(height: 12),

                            // DEPOSIT SECTION
                            _paymentSectionCard(
                              title: 'Security deposit',
                              icon: Icons.account_balance_wallet_outlined,
                              total: deposit,
                              received: depositPaid,
                              pending: currentAmounts['depositDue']!,
                            ),
                            const SizedBox(height: 14),

                            // GRAND TOTALS
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                children: [
                                  _detailRow(
                                    'Total amount',
                                    _formatAmount(total),
                                    Icons.receipt_long_outlined,
                                    isBold: true,
                                  ),
                                  const Divider(height: 4),
                                  _detailRow(
                                    'Total received',
                                    _formatAmount(totalPaid),
                                    Icons.payments_outlined,
                                    valueColor: Colors.green,
                                    isBold: true,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: pending <= 0
                              ? null
                              : () async {
                            Navigator.pop(dialogContext);
                            await _recordPayment(residentData);
                          },
                          icon: Icon(
                            pending <= 0
                                ? Icons.check_circle_rounded
                                : Icons.add_card_rounded,
                          ),
                          label: Text(
                            pending <= 0
                                ? 'All Payments Received'
                                : 'Record a Payment',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: AppColors.primaryBlue,
                            foregroundColor: AppColors.white,
                            disabledBackgroundColor: Colors.grey.shade200,
                            disabledForegroundColor: Colors.grey.shade600,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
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
    );
  }

  // PAYMENT DETAIL ROW
  Widget _detailRow(
      String title,
      String value,
      IconData icon, {
        Color? valueColor,
        bool isBold = false,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withOpacity(0.10),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 16, color: AppColors.primaryBlue),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  // PENDING ROW USED INSIDE THE RECORD PAYMENT DIALOG
  Widget _pendingRow(String title, int amount, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
                color: isBold
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _formatAmount(amount),
            style: TextStyle(
              fontSize: isBold ? 15 : 13,
              fontWeight: FontWeight.w800,
              color: amount > 0 ? Colors.redAccent : Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  // RECORD RENT OR DEPOSIT PAYMENT
  Future<void> _recordPayment(Map<String, dynamic> residentData) async {
    final Map<String, dynamic>? resident = _getResident(residentData);

    if (resident == null || !mounted) return;

    final Map<String, int> amounts = _getPaymentAmounts(resident);

    final int rentDue = amounts['rentDue']!;
    final int depositDue = amounts['depositDue']!;

    if (rentDue <= 0 && depositDue <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No outstanding payment is available.')),
      );
      return;
    }

    final List<String> paymentTypes = [
      if (rentDue > 0) 'Rent',
      if (depositDue > 0) 'Deposit',
    ];

    String selectedType = paymentTypes.first;
    String selectedMethod = _paymentMethods.first;
    final String paymentDate = _currentDate();

    // MONTH THIS RENT PAYMENT BELONGS TO.
    final String paymentMonth = _selectedMonth;

    final TextEditingController amountController = TextEditingController();
    final TextEditingController referenceController = TextEditingController();

    Map<String, dynamic>? result;

    try {
      result = await showDialog<Map<String, dynamic>>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          String? errorMessage;

          return StatefulBuilder(
            builder: (context, setDialogState) {
              final int selectedDue =
              selectedType == 'Rent' ? rentDue : depositDue;

              return Dialog(
                backgroundColor: AppColors.white,
                clipBehavior: Clip.antiAlias,
                insetPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _dialogHeader(
                        resident: resident,
                        title: 'Record a Payment',
                        subtitle: (resident['name'] ?? 'Resident').toString(),
                        onClose: () => Navigator.pop(dialogContext),
                        bottom: _headerPill(
                          Icons.calendar_month_rounded,
                          _monthLabel(paymentMonth),
                        ),
                      ),
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // PENDING SUMMARY
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color:
                                  AppColors.primaryBlue.withOpacity(0.06),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color:
                                    AppColors.primaryBlue.withOpacity(0.14),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'PENDING · ${_monthLabel(paymentMonth).toUpperCase()}',
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.8,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    _pendingRow('Rent', rentDue),
                                    _pendingRow('Security deposit', depositDue),
                                    const Divider(height: 16),
                                    _pendingRow(
                                      'Total pending',
                                      amounts['pending']!,
                                      isBold: true,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),

                              // PAYMENT FOR
                              _fieldLabel('Payment for'),
                              Row(
                                children: [
                                  for (int i = 0;
                                  i < paymentTypes.length;
                                  i++) ...[
                                    if (i > 0) const SizedBox(width: 10),
                                    _paymentTypeTile(
                                      title: paymentTypes[i] == 'Rent'
                                          ? 'Rent'
                                          : 'Deposit',
                                      due: _formatAmount(
                                        paymentTypes[i] == 'Rent'
                                            ? rentDue
                                            : depositDue,
                                      ),
                                      icon: paymentTypes[i] == 'Rent'
                                          ? Icons.home_outlined
                                          : Icons
                                          .account_balance_wallet_outlined,
                                      selected:
                                      selectedType == paymentTypes[i],
                                      onTap: () {
                                        setDialogState(() {
                                          selectedType = paymentTypes[i];
                                          errorMessage = null;
                                        });
                                      },
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 18),

                              // AMOUNT
                              Row(
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Text(
                                        selectedType == 'Rent'
                                            ? 'Rent amount received'
                                            : 'Deposit amount received',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      setDialogState(() {
                                        amountController.text =
                                            selectedDue.toString();
                                        amountController.selection =
                                            TextSelection.collapsed(
                                              offset:
                                              amountController.text.length,
                                            );
                                        errorMessage = null;
                                      });
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryBlue
                                            .withOpacity(0.10),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Text(
                                        'Pay full',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primaryBlue,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              TextField(
                                controller: amountController,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                                decoration: _dialogInputDecoration(
                                  hint: 'Enter amount',
                                  icon: Icons.currency_rupee_rounded,
                                  helper:
                                  'Pending ${selectedType == 'Rent' ? 'rent' : 'deposit'}: ${_formatAmount(selectedDue)} (maximum you can enter)',
                                ),
                                onChanged: (_) {
                                  if (errorMessage != null) {
                                    setDialogState(() {
                                      errorMessage = null;
                                    });
                                  }
                                },
                              ),
                              const SizedBox(height: 18),

                              // PAYMENT METHOD
                              _fieldLabel('Payment method'),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _paymentMethods.map((method) {
                                  final bool isSelected =
                                      selectedMethod == method;

                                  return GestureDetector(
                                    onTap: () {
                                      setDialogState(() {
                                        selectedMethod = method;
                                      });
                                    },
                                    child: AnimatedContainer(
                                      duration:
                                      const Duration(milliseconds: 180),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? AppColors.primaryBlue
                                            : AppColors.white,
                                        borderRadius:
                                        BorderRadius.circular(20),
                                        border: Border.all(
                                          color: isSelected
                                              ? AppColors.primaryBlue
                                              : AppColors.border,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            _methodIcon(method),
                                            size: 15,
                                            color: isSelected
                                                ? AppColors.white
                                                : AppColors.primaryBlue,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            method,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: isSelected
                                                  ? AppColors.white
                                                  : AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 18),

                              // TRANSACTION REFERENCE
                              _fieldLabel('Transaction reference (optional)'),
                              TextField(
                                controller: referenceController,
                                textCapitalization:
                                TextCapitalization.characters,
                                decoration: _dialogInputDecoration(
                                  hint: 'Enter transaction ID or reference',
                                  icon: Icons.receipt_long_outlined,
                                ),
                              ),
                              const SizedBox(height: 18),

                              // PAYMENT DATE
                              _fieldLabel('Payment date'),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  border: Border.all(color: AppColors.border),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_outlined,
                                      size: 18,
                                      color: AppColors.primaryBlue,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      paymentDate,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryBlue
                                            .withOpacity(0.10),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text(
                                        'Today',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primaryBlue,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (errorMessage != null) ...[
                                const SizedBox(height: 14),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(11),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFEEEE),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.red.withOpacity(0.25),
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.error_outline_rounded,
                                        size: 17,
                                        color: Colors.red,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          errorMessage!,
                                          style: const TextStyle(
                                            color: Colors.red,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 10),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  Navigator.pop(dialogContext);
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.textSecondary,
                                  side: BorderSide(color: AppColors.border),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: const Text(
                                  'Cancel',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  backgroundColor: AppColors.primaryBlue,
                                  foregroundColor: AppColors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                onPressed: () {
                                  final int? enteredAmount = int.tryParse(
                                    amountController.text
                                        .replaceAll(',', '')
                                        .trim(),
                                  );

                                  if (enteredAmount == null ||
                                      enteredAmount <= 0) {
                                    setDialogState(() {
                                      errorMessage =
                                      'Please enter a valid amount.';
                                    });
                                    return;
                                  }

                                  if (enteredAmount > selectedDue) {
                                    setDialogState(() {
                                      errorMessage =
                                      'Amount cannot exceed the pending ${selectedType == 'Rent' ? 'rent' : 'deposit'} of ${_formatAmount(selectedDue)}.';
                                    });
                                    return;
                                  }

                                  Navigator.pop(
                                    dialogContext,
                                    <String, dynamic>{
                                      'type': selectedType,
                                      'amount': enteredAmount,
                                      'method': selectedMethod,
                                      'reference':
                                      referenceController.text.trim(),
                                      'date': paymentDate,
                                    },
                                  );
                                },
                                icon: const Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 19,
                                ),
                                label: const Text(
                                  'Save Payment',
                                  style: TextStyle(fontWeight: FontWeight.w700),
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
            },
          );
        },
      );

      if (!mounted || result == null) return;

      final String type = result['type'] as String;
      final int amount = result['amount'] as int;
      final String method = result['method'] as String;
      final String reference = result['reference'] as String;
      final String date = result['date'] as String;

      // UPDATE THE ORIGINAL RESIDENT PAYMENT RECORD.
      if (type == 'Rent') {
        // RENT IS SAVED MONTH-WISE SO EVERY MONTH STARTS FRESH.
        final Map<String, dynamic> rentPaidByMonth = {};

        final dynamic existingByMonth = resident['rentPaidByMonth'];

        if (existingByMonth is Map) {
          existingByMonth.forEach((key, value) {
            rentPaidByMonth[key.toString()] = value;
          });
        }

        // MOVE OLD (NON-MONTHLY) RENT PAID INTO THE CURRENT MONTH.
        if (rentPaidByMonth.isEmpty) {
          final int legacyRentPaid = _readAmount(resident, [
            'rentPaid',
            'paidRent',
            'paidAmount',
          ]);

          if (legacyRentPaid > 0) {
            rentPaidByMonth[_monthKey(DateTime.now())] = legacyRentPaid;
          }
        }

        final int currentRentPaid = _readAmount(rentPaidByMonth, [
          paymentMonth,
        ]);

        rentPaidByMonth[paymentMonth] = currentRentPaid + amount;

        resident['rentPaidByMonth'] = rentPaidByMonth;

        // KEEP THE OLD FIELD IN SYNC FOR THE CURRENT MONTH.
        if (paymentMonth == _monthKey(DateTime.now())) {
          resident['rentPaid'] = rentPaidByMonth[paymentMonth];
        }
      } else {
        final int currentDepositPaid = _readAmount(resident, [
          'depositPaid',
          'paidDeposit',
        ]);

        resident['depositPaid'] = currentDepositPaid + amount;
      }

      resident['paymentDate'] = date;

      // SAVE PAYMENT HISTORY IN THE SHARED RESIDENT RECORD.
      final List<Map<String, dynamic>> history = [];

      final dynamic existingHistory = resident['paymentHistory'];

      if (existingHistory is List) {
        for (final item in existingHistory) {
          if (item is Map) {
            history.add(Map<String, dynamic>.from(item));
          }
        }
      }

      history.add({
        'type': type,
        'amount': amount,
        'method': method,
        'transactionReference': reference,
        'date': date,
        'month': paymentMonth,
      });

      resident['paymentHistory'] = history;

      if (!mounted) return;

      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${_formatAmount(amount)} $type payment recorded successfully.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } finally {
      // Wait until the dialog route has closed and its widgets have
      // finished unmounting before disposing the controllers.
      await WidgetsBinding.instance.endOfFrame;

      amountController.dispose();
      referenceController.dispose();
    }
  }

  // FILTERED RESIDENTS
  List<Map<String, dynamic>> get _filteredResidents {
    return _residents.where((resident) {
      final String status = (resident['status'] ?? 'Unpaid').toString();

      final String name = (resident['name'] ?? '').toString().toLowerCase();

      final bool matchesFilter = _selectedFilter == 'All' ||
          (_selectedFilter == 'Paid' ? status == 'Paid' : status != 'Paid');

      final bool matchesSearch = name.contains(_searchQuery.toLowerCase());

      return matchesFilter && matchesSearch;
    }).toList();
  }

  int get _paidCount {
    return _residents.where((resident) => resident['status'] == 'Paid').length;
  }

  int get _unpaidCount {
    return _residents.where((resident) => resident['status'] != 'Paid').length;
  }

  // FORMAT AMOUNT
  String _formatAmount(int amount) {
    return '₹ ${amount.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (match) => '${match.group(1)},')}';
  }

  // MONTH SELECTOR
  Widget _buildMonthSelector() {
    final bool isCurrentMonth = _selectedMonth == _monthKey(DateTime.now());

    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => _shiftMonth(-1),
            icon: const Icon(
              Icons.chevron_left_rounded,
              color: AppColors.primaryBlue,
            ),
          ),
          Expanded(
            child: Text(
              _monthLabel(_selectedMonth),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          IconButton(
            onPressed: isCurrentMonth ? null : () => _shiftMonth(1),
            icon: Icon(
              Icons.chevron_right_rounded,
              color: isCurrentMonth
                  ? Colors.grey.shade400
                  : AppColors.primaryBlue,
            ),
          ),
        ],
      ),
    );
  }

  // FILTER CHIP
  Widget _filterChip({required String title, required int count}) {
    final bool isSelected = _selectedFilter == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = title;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryBlue : AppColors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? AppColors.primaryBlue : AppColors.border,
          ),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: AppColors.primaryBlue.withOpacity(0.30),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color:
                isSelected ? AppColors.white : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.white.withOpacity(0.20)
                    : const Color(0xFFF0F2F4),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color:
                  isSelected ? AppColors.white : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // SEARCH BAR
  Widget _buildSearchBar() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.07),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Search resident...',
          hintStyle: const TextStyle(fontSize: 13, color: AppColors.textLight),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 22,
            color: AppColors.primaryBlue,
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
              size: 18,
              color: AppColors.textSecondary,
            ),
          )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 15,
          ),
        ),
      ),
    );
  }

  // SUMMARY CARD
  Widget _buildSummaryCard() {
    final int totalResidents = _residents.length;

    final int paidAmount = _residents.fold<int>(
      0,
          (sum, resident) =>
      sum + ((resident['paidAmount'] as num?)?.toInt() ?? 0),
    );

    final int unpaidAmount = _residents.fold<int>(
      0,
          (sum, resident) =>
      sum + ((resident['dueAmount'] as num?)?.toInt() ?? 0),
    );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryBlue,
            AppColors.primaryBlue.withOpacity(0.78),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.30),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            // Decorative translucent circles.
            Positioned(
              right: -26,
              top: -30,
              child: Container(
                height: 110,
                width: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.white.withOpacity(0.10),
                ),
              ),
            ),
            Positioned(
              left: -22,
              bottom: -34,
              child: Container(
                height: 90,
                width: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.white.withOpacity(0.08),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 20),
              child: Row(
                children: [
                  Expanded(
                    child: _summaryItem(
                      title: 'Residents',
                      value: totalResidents.toString(),
                      icon: Icons.people_outline_rounded,
                      iconColor: AppColors.primaryBlue,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 60,
                    color: AppColors.white.withOpacity(0.25),
                  ),
                  Expanded(
                    child: _summaryItem(
                      title: 'Paid',
                      value: _formatAmount(paidAmount),
                      icon: Icons.check_circle_outline_rounded,
                      iconColor: Colors.green,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 60,
                    color: AppColors.white.withOpacity(0.25),
                  ),
                  Expanded(
                    child: _summaryItem(
                      title: 'Due',
                      value: _formatAmount(unpaidAmount),
                      icon: Icons.pending_actions_rounded,
                      iconColor: Colors.redAccent,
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

  Widget _summaryItem({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(icon, size: 22, color: iconColor),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
              color: AppColors.white.withOpacity(0.85),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // RESIDENT PAYMENT CARD
  Widget _buildResidentCard(Map<String, dynamic> resident) {
    final String name = (resident['name'] ?? '').toString();
    final String room = (resident['room'] ?? 'Room not assigned').toString();
    final int amount = (resident['amount'] as num?)?.toInt() ?? 0;
    final String status = (resident['status'] ?? 'Unpaid').toString();
    final String date = (resident['date'] ?? '').toString();
    final String initial =
    (resident['initial'] ??
        (name.isNotEmpty ? name[0].toUpperCase() : '?'))
        .toString();

    // READ THE IMAGE PATH SAVED FOR THIS RESIDENT.
    final String photoPath = (resident['photoPath'] ?? '').toString();

    final bool isPaid = status == 'Paid';
    final bool isPartial = status == 'Partial';

    final Color statusColor = isPaid
        ? Colors.green
        : isPartial
        ? Colors.orange
        : Colors.redAccent;

    return GestureDetector(
      onTap: () => _showPaymentDetails(resident),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 5, color: statusColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.primaryBlue.withOpacity(0.20),
                                AppColors.primaryBlue.withOpacity(0.07),
                              ],
                            ),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primaryBlue.withOpacity(0.25),
                              width: 1.5,
                            ),
                          ),
                          child: ClipOval(
                            child: photoPath.isNotEmpty
                                ? Image.file(
                              File(photoPath),
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Center(
                                  child: Text(
                                    initial,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                                );
                              },
                            )
                                : Center(
                              child: Text(
                                initial,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryBlue,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name.isEmpty ? 'Unnamed Resident' : name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.meeting_room_outlined,
                                    size: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      room,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (date.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_outlined,
                                      size: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        'Last payment: $date',
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              _formatAmount(amount),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isPaid
                                    ? const Color(0xFFE7F7EF)
                                    : isPartial
                                    ? const Color(0xFFFFF4E5)
                                    : const Color(0xFFFFEEEE),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: statusColor.withOpacity(0.25),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isPaid
                                        ? Icons.check_circle_rounded
                                        : isPartial
                                        ? Icons.timelapse_rounded
                                        : Icons.error_outline_rounded,
                                    size: 13,
                                    color: statusColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    status,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: statusColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'View details',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // EMPTY STATE
  Widget _buildEmptyState() {
    String message;

    if (_searchQuery.isNotEmpty) {
      message = 'No resident found';
    } else if (_selectedFilter == 'Paid') {
      message = 'No paid residents';
    } else if (_selectedFilter == 'Unpaid') {
      message = 'No unpaid residents';
    } else {
      message = 'No residents found';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 55, horizontal: 20),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primaryBlue.withOpacity(0.16),
                  AppColors.primaryBlue.withOpacity(0.05),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.people_outline_rounded,
              size: 34,
              color: AppColors.primaryBlue,
            ),
          ),
          const SizedBox(height: 15),
          Text(
            message,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Try changing the filter or search again.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  // BUILD
  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> residents = _filteredResidents;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: false,
        titleSpacing: 16,
        toolbarHeight: 64,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(24),
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primaryBlue,
                AppColors.primaryBlue.withOpacity(0.78),
              ],
            ),
          ),
        ),
        title: const Text(
          'Payments',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummaryCard(),
                    const SizedBox(height: 20),
                    _buildMonthSelector(),
                    const SizedBox(height: 16),
                    _buildSearchBar(),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      child: Row(
                        children: [
                          _filterChip(title: 'All', count: _residents.length),
                          const SizedBox(width: 8),
                          _filterChip(title: 'Paid', count: _paidCount),
                          const SizedBox(width: 8),
                          _filterChip(title: 'Unpaid', count: _unpaidCount),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 4,
                              height: 18,
                              decoration: BoxDecoration(
                                color: AppColors.primaryBlue,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Resident Payments',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${residents.length} resident'
                                '${residents.length == 1 ? '' : 's'}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (residents.isEmpty)
                      _buildEmptyState()
                    else
                      ...residents.map(
                            (resident) => _buildResidentCard(resident),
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
}