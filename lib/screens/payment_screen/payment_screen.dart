import 'dart:io';

import 'package:flutter/material.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/constants/api_config.dart';
import 'package:apna_pg/core/network/api_service.dart';
import 'package:apna_pg/services/resident_data_service.dart';
import 'package:apna_pg/services/payment_receipt_service.dart';

class PaymentScreen extends StatefulWidget {
  final VoidCallback onMenuPressed;

  const PaymentScreen({super.key, required this.onMenuPressed});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selectedFilter = 'All';

  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  bool _isLoadingPayments = false;

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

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

  // HOW MANY MONTHS AHEAD THE OWNER CAN OPEN (FOR ADVANCE PAYMENTS).
  static const int _advanceMonths = 3;

  // MONTH HELPERS
  static String _monthKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}';
  }

  // LAST MONTH THE OWNER IS ALLOWED TO OPEN.
  String _maxMonthKey() {
    final DateTime now = DateTime.now();

    return _monthKey(DateTime(now.year, now.month + _advanceMonths));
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

    // DO NOT ALLOW MONTHS BEYOND THE ADVANCE LIMIT.
    if (newKey.compareTo(_maxMonthKey()) > 0) return;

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

  // RENT FOR A PARTICULAR MONTH. ONCE A MONTH HAS A PAYMENT, ITS RENT IS
  // FROZEN SO A LATER RENT INCREASE DOES NOT CHANGE OLD MONTHS.
  int _rentForMonth(Map<String, dynamic> resident, String monthKey) {
    final dynamic byMonth = resident['rentByMonth'];

    if (byMonth is Map && byMonth[monthKey] != null) {
      final int saved = _readAmount(
        Map<String, dynamic>.from(byMonth),
        [monthKey],
      );

      if (saved > 0) return saved;
    }

    return _readAmount(resident, ['rent', 'monthlyRent', 'rentAmount']);
  }

  // FREEZE THE RENT OF A MONTH THE FIRST TIME A PAYMENT IS SAVED FOR IT.
  void _saveRentSnapshot(Map<String, dynamic> resident, String monthKey) {
    final Map<String, dynamic> byMonth = {};

    final dynamic existing = resident['rentByMonth'];

    if (existing is Map) {
      existing.forEach((key, value) {
        byMonth[key.toString()] = value;
      });
    }

    if (!byMonth.containsKey(monthKey)) {
      final int currentRent = _readAmount(resident, [
        'rent',
        'monthlyRent',
        'rentAmount',
      ]);

      if (currentRent > 0) {
        byMonth[monthKey] = currentRent;
      }
    }

    resident['rentByMonth'] = byMonth;
  }

  // THE DEPOSIT IS A ONE-TIME PAYMENT. IT IS SHOWN IN THE JOINING MONTH, AND
  // IN THE CURRENT MONTH WHILE IT IS STILL UNPAID. IT IS NOT ADDED TO OTHER
  // MONTHS.
  bool _depositApplies(
      Map<String, dynamic> resident,
      String monthKey,
      int deposit,
      int depositPaid,
      ) {
    if (deposit <= 0) return false;

    final String joined = _joinedMonth(resident) ?? _monthKey(DateTime.now());

    if (monthKey == joined) return true;

    return monthKey == _monthKey(DateTime.now()) && depositPaid < deposit;
  }

  // DUE DAY OF THE MONTH (DEFAULT 5TH)
  int _readDueDay(Map<String, dynamic> resident) {
    final int day = _readAmount(resident, ['dueDay']);

    return day >= 1 && day <= 28 ? day : 5;
  }

  // A MONTH IS OVERDUE WHEN ITS DUE DAY HAS PASSED
  bool _isOverdue(Map<String, dynamic> resident, String monthKey) {
    final DateTime now = DateTime.now();
    final int compare = monthKey.compareTo(_monthKey(now));

    if (compare < 0) return true;
    if (compare > 0) return false;

    return now.day > _readDueDay(resident);
  }

  // PAYMENT HISTORY (SHARED WITH THE RESIDENT SCREEN).
  // OLD ENTRIES WITHOUT AN id OR status ARE TREATED AS CONFIRMED.
  List<Map<String, dynamic>> _readHistory(Map<String, dynamic> resident) {
    final List<Map<String, dynamic>> history = [];

    final dynamic raw = resident['paymentHistory'];

    if (raw is List) {
      for (int i = 0; i < raw.length; i++) {
        final dynamic item = raw[i];

        if (item is Map) {
          final Map<String, dynamic> entry = Map<String, dynamic>.from(item);

          entry['id'] = (entry['id'] ?? 'legacy_$i').toString();
          entry['status'] = (entry['status'] ?? 'confirmed').toString();

          history.add(entry);
        }
      }
    }

    return history;
  }

  String _newPaymentId() {
    return 'p${DateTime.now().microsecondsSinceEpoch}';
  }

  // DATE OF THE LAST CONFIRMED PAYMENT IN A MONTH
  String _lastPaymentDate(Map<String, dynamic> resident, String monthKey) {
    final List<Map<String, dynamic>> history = _readHistory(resident);

    final List<Map<String, dynamic>> entries = history
        .where(
          (entry) =>
      entry['status'] == 'confirmed' &&
          (entry['month'] ?? '').toString() == monthKey,
    )
        .toList();

    if (entries.isNotEmpty) {
      return (entries.last['date'] ?? '').toString();
    }

    // OLD RECORDS WITHOUT HISTORY COUNT FOR THE CURRENT MONTH ONLY.
    if (history.isEmpty && monthKey == _monthKey(DateTime.now())) {
      return (resident['paymentDate'] ??
          resident['paidDate'] ??
          resident['date'] ??
          '')
          .toString();
    }

    return '';
  }

  // RENT PAID BY MONTH (INCLUDING OLD NON-MONTHLY RENT MOVED INTO THIS MONTH)
  Map<String, dynamic> _rentPaidMapFor(Map<String, dynamic> resident) {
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

    return rentPaidByMonth;
  }

  // ADD A CONFIRMED PAYMENT TO THE RESIDENT TOTALS
  void _applyPaymentToTotals(
      Map<String, dynamic> resident,
      String type,
      int amount,
      String paymentMonth,
      ) {
    if (type == 'Rent') {
      // RENT IS SAVED MONTH-WISE SO EVERY MONTH STARTS FRESH.
      final Map<String, dynamic> rentPaidByMonth = _rentPaidMapFor(resident);

      final int currentRentPaid = _readAmount(rentPaidByMonth, [
        paymentMonth,
      ]);

      rentPaidByMonth[paymentMonth] = currentRentPaid + amount;

      resident['rentPaidByMonth'] = rentPaidByMonth;

      // KEEP THE OLD FIELD IN SYNC FOR THE CURRENT MONTH.
      if (paymentMonth == _monthKey(DateTime.now())) {
        resident['rentPaid'] = rentPaidByMonth[paymentMonth];
      }

      _saveRentSnapshot(resident, paymentMonth);
    } else {
      final int currentDepositPaid = _readAmount(resident, [
        'depositPaid',
        'paidDeposit',
      ]);

      resident['depositPaid'] = currentDepositPaid + amount;
    }
  }

  // TAKE A REVERSED PAYMENT OUT OF THE RESIDENT TOTALS
  void _removePaymentFromTotals(
      Map<String, dynamic> resident,
      String type,
      int amount,
      String paymentMonth,
      ) {
    if (type == 'Rent') {
      final Map<String, dynamic> rentPaidByMonth = _rentPaidMapFor(resident);

      final int currentRentPaid = _readAmount(rentPaidByMonth, [
        paymentMonth,
      ]);

      rentPaidByMonth[paymentMonth] =
      currentRentPaid > amount ? currentRentPaid - amount : 0;

      resident['rentPaidByMonth'] = rentPaidByMonth;

      if (paymentMonth == _monthKey(DateTime.now())) {
        resident['rentPaid'] = rentPaidByMonth[paymentMonth];
      }
    } else {
      final int currentDepositPaid = _readAmount(resident, [
        'depositPaid',
        'paidDeposit',
      ]);

      resident['depositPaid'] =
      currentDepositPaid > amount ? currentDepositPaid - amount : 0;
    }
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

      final int rent = _rentForMonth(resident, _selectedMonth);

      final int fullDeposit = _readAmount(resident, [
        'deposit',
        'depositAmount',
      ]);

      final int fullDepositPaid = _readAmount(resident, [
        'depositPaid',
        'paidDeposit',
      ]);

      // DEPOSIT IS ONE-TIME, SO IT IS NOT PART OF EVERY MONTH.
      final bool depositApplies = _depositApplies(
        resident,
        _selectedMonth,
        fullDeposit,
        fullDepositPaid,
      );

      final int deposit = depositApplies ? fullDeposit : 0;

      final int rentPaid = _readRentPaid(resident, _selectedMonth);

      final int depositPaid = depositApplies ? fullDepositPaid : 0;

      final bool hasPaymentFields = rent > 0 || fullDeposit > 0;

      final int totalAmount = rent + deposit;
      final int totalPaid = rentPaid + depositPaid;

      final int dueAmount = totalAmount > totalPaid
          ? totalAmount - totalPaid
          : 0;

      final String status = hasPaymentFields
          ? (dueAmount == 0
          ? 'Paid'
          : _isOverdue(resident, _selectedMonth)
          ? 'Overdue'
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
        'date': _lastPaymentDate(resident, _selectedMonth),
        'initial': (resident['name'] ?? '').toString().isNotEmpty
            ? resident['name'].toString()[0].toUpperCase()
            : '?',
      };
    }).toList();
  }

  // PAYMENT REQUESTS SENT BY RESIDENTS THAT WAIT FOR THE OWNER
  List<Map<String, dynamic>> get _pendingRequests {
    final List<Map<String, dynamic>> requests = [];

    for (int i = 0; i < ResidentDataService.residents.length; i++) {
      final Map<String, dynamic> resident = ResidentDataService.residents[i];

      for (final Map<String, dynamic> entry in _readHistory(resident)) {
        if (entry['status'] == 'pending') {
          requests.add(<String, dynamic>{
            'resident': resident,
            'entry': entry,
          });
        }
      }
    }

    return requests;
  }

  // READ AMOUNT SAFELY
  int _readAmount(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final value = data[key];

      if (value is num) {
        return value.toInt();
      }

      if (value != null) {
        final String cleaned =
        value.toString().replaceAll(',', '').replaceAll('₹', '').trim();

        final int? parsedInt = int.tryParse(cleaned);
        if (parsedInt != null) {
          return parsedInt;
        }

        final double? parsedDouble = double.tryParse(cleaned);
        if (parsedDouble != null) {
          return parsedDouble.round();
        }
      }
    }

    return 0;
  }


  // ------------------------------------------------------------
  // PAYMENT BACKEND INTEGRATION
  // ------------------------------------------------------------

  String _buildPhotoUrl(dynamic photoPath) {
    final String path = (photoPath ?? '').toString().trim();

    if (path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }

    return Uri.parse(ApiConfig.baseUrl)
        .resolve(path.replaceFirst(RegExp(r'^/+'), ''))
        .toString();
  }

  // SHOW THE PAYMENT SCREENSHOT UPLOADED BY THE RESIDENT.
  // SHOW THE PAYMENT SCREENSHOT UPLOADED BY THE RESIDENT.
  Future<void> _showPaymentProof(String imageUrl) async {
    if (imageUrl.isEmpty) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final double maxHeight = MediaQuery.of(dialogContext).size.height * 0.85;

        return Dialog(
          backgroundColor: AppColors.white,
          insetPadding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Payment Screenshot',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Flexible(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: InteractiveViewer(
                        minScale: 1,
                        maxScale: 4,
                        child: Image.network(
                          imageUrl,
                          width: double.infinity,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return const SizedBox(
                              height: 220,
                              child: Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return const SizedBox(
                              height: 180,
                              child: Center(
                                child: Text(
                                  'Unable to load payment screenshot.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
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

  int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse((value ?? '').toString());
  }

  List<dynamic> _responseList(
      Map<String, dynamic> response,
      String key,
      ) {
    final dynamic data = response['data'];

    if (data is List) return data;

    if (data is Map && data[key] is List) {
      return data[key] as List;
    }

    if (response[key] is List) {
      return response[key] as List;
    }

    return [];
  }

  String _formatDatabaseDate(dynamic value) {
    final String raw = (value ?? '').toString().trim();
    if (raw.isEmpty) return '';

    final DateTime? parsed = DateTime.tryParse(raw);
    if (parsed != null) return _formatDate(parsed);

    final List<String> parts = raw.split(RegExp(r'[/.-]'));
    if (parts.length == 3) {
      final int? first = int.tryParse(parts[0]);
      final int? second = int.tryParse(parts[1]);
      final int? third = int.tryParse(parts[2]);

      if (first != null && second != null && third != null) {
        if (parts[0].length == 4) {
          return '${third.toString().padLeft(2, '0')}/'
              '${second.toString().padLeft(2, '0')}/$first';
        }

        return '${first.toString().padLeft(2, '0')}/'
            '${second.toString().padLeft(2, '0')}/$third';
      }
    }

    return raw;
  }

  String _databaseDate(String displayDate) {
    final List<String> parts = displayDate.split('/');
    if (parts.length != 3) return displayDate;

    return '${parts[2]}-${parts[1].padLeft(2, '0')}-'
        '${parts[0].padLeft(2, '0')}';
  }

  String _paymentTypeFromDatabase(dynamic value) {
    final String type = (value ?? '').toString().toLowerCase();

    if (type == 'security_deposit' ||
        type == 'deposit' ||
        type == 'security deposit') {
      return 'Deposit';
    }

    if (type == 'other') return 'Other';

    return 'Rent';
  }

  String _paymentTypeForDatabase(String value) {
    if (value.toLowerCase() == 'deposit') return 'security_deposit';
    if (value.toLowerCase() == 'other') return 'other';
    return 'rent';
  }

  String _paymentMethodFromDatabase(dynamic value) {
    final String method = (value ?? '').toString().toLowerCase();

    switch (method) {
      case 'cash':
        return 'Cash';
      case 'upi':
        return 'UPI';
      case 'bank_transfer':
      case 'bank transfer':
        return 'Bank Transfer';
      case 'card':
        return 'Card';
      case 'other':
        return 'Other';
      default:
        return method.isEmpty
            ? ''
            : method
            .split(RegExp(r'[_\s]+'))
            .map((part) => part.isEmpty
            ? part
            : '${part[0].toUpperCase()}${part.substring(1)}')
            .join(' ');
    }
  }

  String _paymentMethodForDatabase(String value) {
    switch (value.toLowerCase()) {
      case 'bank transfer':
        return 'bank_transfer';
      case 'upi':
        return 'upi';
      case 'card':
        return 'card';
      case 'other':
        return 'other';
      default:
        return 'cash';
    }
  }

  String _paymentStatusFromDatabase(dynamic value) {
    final String status = (value ?? '').toString().toLowerCase();

    if (status == 'paid' || status == 'confirmed') return 'confirmed';
    if (status == 'pending') return 'pending';
    if (status == 'rejected') return 'rejected';
    if (status == 'reversed') return 'reversed';

    return status.isEmpty ? 'confirmed' : status;
  }

  Map<String, dynamic>? _findResidentById(dynamic residentId) {
    final int? id = _toInt(residentId);
    if (id == null) return null;

    for (final Map<String, dynamic> resident
    in ResidentDataService.residents) {
      if (_toInt(resident['residentId'] ?? resident['resident_id'] ??
          resident['id']) ==
          id) {
        return resident;
      }
    }

    return null;
  }

  Future<void> _loadResidentRecordsIfNeeded(
      List<Map<String, dynamic>> pgs,
      ) async {
    if (ResidentDataService.residents.isNotEmpty) return;

    final List<Map<String, dynamic>> fetchedResidents = [];

    for (final Map<String, dynamic> pg in pgs) {
      final int? pgId = _toInt(pg['id'] ?? pg['pg_id']);
      if (pgId == null || pgId <= 0) continue;

      final String pgName =
      (pg['pg_name'] ?? pg['name'] ?? '').toString();

      final response = await ApiService.getAllResidents(pgId: pgId);
      for (final dynamic item in _responseList(response, 'residents')) {
        if (item is! Map) continue;

        final Map<String, dynamic> resident =
        Map<String, dynamic>.from(item);

        fetchedResidents.add({
          ...resident,
          'residentId': resident['resident_id'] ?? resident['id'],
          'pgId': pgId,
          'pg': pgName,
          'name': resident['full_name'] ?? resident['name'] ?? '',
          'phone': resident['phone'] ?? '',
          'roomId': resident['room_id'],
          'room': resident['room_number']?.toString() ?? '',
          'bedId': resident['bed_id'],
          'bed': resident['bed_number']?.toString() ?? '',
          'photoPath': _buildPhotoUrl(
            resident['photo_path'] ?? resident['photoPath'],
          ),
          'rent': resident['monthly_rent'] ??
              resident['rent'] ??
              resident['monthlyRent'] ??
              0,
          'deposit': resident['security_deposit'] ??
              resident['deposit'] ??
              resident['depositAmount'] ??
              0,
          'joiningDate': resident['joining_date'] ??
              resident['joiningDate'] ??
              '',
        });
      }
    }

    ResidentDataService.residents
      ..clear()
      ..addAll(fetchedResidents);
  }

  void _rebuildPaymentTotals(Map<String, dynamic> resident) {
    final Map<String, dynamic> rentByMonth = {};
    int depositPaid = 0;

    for (final Map<String, dynamic> entry in _readHistory(resident)) {
      if (entry['status'] != 'confirmed') continue;

      final String type = (entry['type'] ?? 'Rent').toString();
      final int amount = _readAmount(entry, ['amount']);

      if (type == 'Rent') {
        final String month = (entry['month'] ?? '').toString();
        if (month.isEmpty) continue;

        rentByMonth[month] =
            _readAmount(rentByMonth, [month]) + amount;
      } else if (type == 'Deposit') {
        depositPaid += amount;
      }
    }

    resident['rentPaidByMonth'] = rentByMonth;
    resident['rentPaid'] =
        _readAmount(rentByMonth, [_monthKey(DateTime.now())]);
    resident['depositPaid'] = depositPaid;
  }

  Future<void> _loadPayments({bool showError = true}) async {
    if (_isLoadingPayments) return;

    _isLoadingPayments = true;

    try {
      final pgResponse = await ApiService.getAllPGs();
      final List<Map<String, dynamic>> pgs = _responseList(
        pgResponse,
        'pgs',
      ).whereType<Map>().map((item) {
        return Map<String, dynamic>.from(item);
      }).toList();

      if (pgs.isEmpty) {
        if (mounted) setState(() {});
        return;
      }

      await _loadResidentRecordsIfNeeded(pgs);

      for (final Map<String, dynamic> resident
      in ResidentDataService.residents) {
        resident['rent'] ??= resident['monthly_rent'] ??
            resident['monthlyRent'] ??
            0;
        resident['deposit'] ??= resident['security_deposit'] ??
            resident['depositAmount'] ??
            0;
        resident['joiningDate'] ??= resident['joining_date'] ?? '';
      }

      final Map<int, List<Map<String, dynamic>>> paymentsByResident = {};

      for (final Map<String, dynamic> pg in pgs) {
        final int? pgId = _toInt(pg['id'] ?? pg['pg_id']);
        if (pgId == null || pgId <= 0) continue;

        final response = await ApiService.getAllPayments(pgId: pgId);

        for (final dynamic item in _responseList(response, 'payments')) {
          if (item is! Map) continue;

          final Map<String, dynamic> payment =
          Map<String, dynamic>.from(item);

          final int? residentId = _toInt(
            payment['resident_id'] ?? payment['residentId'],
          );
          if (residentId == null) continue;

          final String date = _formatDatabaseDate(
            payment['payment_date'] ?? payment['date'],
          );

          final DateTime? parsedDate = DateTime.tryParse(
            (payment['payment_date'] ?? '').toString(),
          );

          final String month = (payment['billing_month'] ?? '')
              .toString()
              .trim()
              .isNotEmpty
              ? payment['billing_month'].toString()
              : parsedDate != null
              ? _monthKey(parsedDate)
              : _monthKey(DateTime.now());

          final String status = _paymentStatusFromDatabase(
            payment['status'],
          );

          final int paymentId = _toInt(
            payment['payment_id'] ?? payment['id'],
          ) ??
              0;

          final Map<String, dynamic> entry = {
            'id': paymentId > 0
                ? paymentId.toString()
                : _newPaymentId(),
            'backendPaymentId': paymentId,
            'type': _paymentTypeFromDatabase(
              payment['payment_type'] ?? payment['type'],
            ),
            'amount': _readAmount(payment, ['amount']),
            'method': _paymentMethodFromDatabase(
              payment['payment_method'] ?? payment['method'],
            ),
            'transactionReference':
            (payment['reference_number'] ??
                payment['transactionReference'] ??
                '')
                .toString(),
            'date': date,
            'month': month,
            'status': status,
            'createdBy': payment['created_by'] ?? '',
            'proofUrl': _buildPhotoUrl(
              payment['proof_path'] ?? payment['proofUrl'],
            ),
            'rejectReason':
            (payment['reject_reason'] ?? payment['rejectReason'] ?? '')
                .toString(),
          };

          paymentsByResident
              .putIfAbsent(residentId, () => [])
              .add(entry);
        }
      }

      for (final Map<String, dynamic> resident
      in ResidentDataService.residents) {
        final int? residentId = _toInt(
          resident['residentId'] ??
              resident['resident_id'] ??
              resident['id'],
        );

        if (residentId == null) continue;

        final List<Map<String, dynamic>> history =
            paymentsByResident[residentId] ?? [];

        history.sort((a, b) {
          final int aId = _toInt(a['backendPaymentId']) ?? 0;
          final int bId = _toInt(b['backendPaymentId']) ?? 0;
          return aId.compareTo(bId);
        });

        resident['paymentHistory'] = history;
        _rebuildPaymentTotals(resident);
      }

      if (mounted) setState(() {});
    } catch (e) {
      debugPrint('LOAD PAYMENTS ERROR: $e');

      if (mounted && showError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unable to load payments: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      _isLoadingPayments = false;
    }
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

  // CALCULATE PAYMENT DETAILS (FOR THE SELECTED MONTH UNLESS A MONTH IS GIVEN)
  Map<String, int> _getPaymentAmounts(
      Map<String, dynamic> resident, [
        String? monthKey,
      ]) {
    final String month = monthKey ?? _selectedMonth;

    final int rent = _rentForMonth(resident, month);

    final int fullDeposit = _readAmount(resident, [
      'deposit',
      'depositAmount',
    ]);

    final int fullDepositPaid = _readAmount(resident, [
      'depositPaid',
      'paidDeposit',
    ]);

    // DEPOSIT IS ONE-TIME, SO IT IS NOT PART OF EVERY MONTH.
    final bool depositApplies = _depositApplies(
      resident,
      month,
      fullDeposit,
      fullDepositPaid,
    );

    final int deposit = depositApplies ? fullDeposit : 0;

    final int rentPaid = _readRentPaid(resident, month);

    final int depositPaid = depositApplies ? fullDepositPaid : 0;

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
      'depositFullDue':
      fullDeposit > fullDepositPaid ? fullDeposit - fullDepositPaid : 0,
      'total': total,
      'totalPaid': totalPaid,
      'pending': pending,
    };
  }

  // FORMAT A DATE AS dd/MM/yyyy
  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  // CURRENT DATE
  String _currentDate() {
    return _formatDate(DateTime.now());
  }

  // ---------------------------------------------------------------------------
  // DIALOG HELPERS (USED BY BOTH DIALOGS)
  // ---------------------------------------------------------------------------

  // DISPLAY A LOCAL OR NETWORK RESIDENT PHOTO, WITH INITIAL AS FALLBACK.
  Widget _residentPhoto(String photoPath, double size, Widget fallback) {
    if (photoPath.isEmpty) return fallback;

    final bool isNetworkPhoto =
        photoPath.startsWith('http://') || photoPath.startsWith('https://');

    if (isNetworkPhoto) {
      return Image.network(
        photoPath,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    }

    return Image.file(
      File(photoPath),
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }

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
        child: _residentPhoto(photoPath, size, initialWidget()),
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

  // ONE PAYMENT ENTRY INSIDE THE DETAILS DIALOG (WITH REVERSE BUTTON)

  Widget _historyEntryTile(
      Map<String, dynamic> entry, {
        required Map<String, dynamic> resident,
        required String pgName,
        VoidCallback? onReverse,
      }) {
    final String status = (entry['status'] ?? 'confirmed').toString();
    final bool reversed = status == 'reversed';
    final String type = (entry['type'] ?? 'Rent').toString();
    final String method = (entry['method'] ?? '').toString();
    final String reference =
    (entry['transactionReference'] ?? '').toString();
    final String date = (entry['date'] ?? '').toString();
    final int amount = _readAmount(entry, ['amount']);

    final String details = [
      if (date.isNotEmpty) date,
      if (method.isNotEmpty) method,
      if (reference.isNotEmpty) reference,
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type == 'Rent' ? 'Rent' : 'Deposit',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: reversed
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                    decoration:
                    reversed ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  details,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatAmount(amount),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: reversed
                      ? AppColors.textSecondary
                      : Colors.green,
                  decoration:
                  reversed ? TextDecoration.lineThrough : null,
                ),
              ),
              if (reversed)
                const Text(
                  'Reversed',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                )
              else ...[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () async {
                        if (status != 'confirmed') return;

                        final int? residentId = _toInt(
                          resident['residentId'] ??
                              resident['resident_id'] ??
                              resident['id'],
                        );

                        if (residentId == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Resident ID is missing.'),
                            ),
                          );
                          return;
                        }

                        final int? pgId = _toInt(
                          resident['pgId'] ?? resident['pg_id'],
                        );

                        if (pgId == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('PG ID is missing.'),
                            ),
                          );
                          return;
                        }

                        final String receiptNumber =
                            'APG-${(entry['backendPaymentId'] ?? entry['id'] ?? DateTime.now().millisecondsSinceEpoch)}';

                        try {
                          await PaymentReceiptService.shareReceipt(
                            receiptNumber: receiptNumber,
                            pgName: pgName,
                            residentName: (resident['name'] ?? 'Resident').toString(),
                            residentId: residentId.toString(),
                            paymentType: type,
                            amount: amount.toString(),
                            paymentMethod: method,
                            paymentDate: date,
                            paymentMonth: _monthLabel(
                              (entry['month'] ?? _selectedMonth).toString(),
                            ),
                            transactionReference: reference,
                            receivedBy: 'Owner',
                          );
                        } catch (e) {
                          if (!mounted) return;

                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: Text('Unable to generate receipt: $e'),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                        }
                      },
                      icon: const Icon(
                        Icons.picture_as_pdf_outlined,
                        color: AppColors.primaryBlue,
                        size: 19,
                      ),
                      tooltip: 'Share receipt',
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 30,
                        minHeight: 30,
                      ),
                    ),
                    if (onReverse != null)
                      GestureDetector(
                        onTap: onReverse,
                        child: const Padding(
                          padding: EdgeInsets.only(left: 5, top: 3),
                          child: Text(
                            'Reverse',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.redAccent,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }


  // REVERSE A WRONG PAYMENT ENTRY (UNDO)
  Future<bool> _reversePayment(
      BuildContext dialogContext,
      Map<String, dynamic> resident,
      Map<String, dynamic> entry,
      ) async {
    final String type = (entry['type'] ?? 'Rent').toString();
    final int amount = _readAmount(entry, ['amount']);
    final String month = (entry['month'] ?? _selectedMonth).toString();

    final bool? confirmed = await showDialog<bool>(
      context: dialogContext,
      builder: (confirmContext) {
        return AlertDialog(
          title: const Text('Reverse this payment?'),
          content: Text(
            '${_formatAmount(amount)} $type payment will be removed from the '
                'totals. This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(confirmContext, false),
              child: const Text('Keep'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(confirmContext, true),
              child: const Text(
                'Reverse',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return false;

    final int? paymentId = _toInt(
      entry['backendPaymentId'] ?? entry['id'],
    );

    if (paymentId == null || paymentId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment ID is missing. Please refresh payments.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return false;
    }

    try {
      final response = await ApiService.reversePayment(
        paymentId: paymentId,
      );

      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'Payment reversal failed.');
      }

      // Update local totals only after MySQL confirms the reversal.
      _removePaymentFromTotals(resident, type, amount, month);

      final List<Map<String, dynamic>> history = _readHistory(resident);
      final int index = history.indexWhere(
            (item) => item['id'].toString() == entry['id'].toString(),
      );

      if (index != -1) {
        history[index]['status'] = 'reversed';
        history[index]['reversedOn'] = _currentDate();
      }

      resident['paymentHistory'] = history;

      if (!mounted) return false;

      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment reversed successfully.'),
          backgroundColor: Colors.green,
        ),
      );

      return true;
    } catch (e) {
      if (!mounted) return false;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to reverse payment: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );

      return false;
    }
  }

  // CONFIRM A PAYMENT REQUEST SENT BY A RESIDENT
  Future<void> _confirmRequest(Map<String, dynamic> request) async {
    final Map<String, dynamic> resident =
    request['resident'] as Map<String, dynamic>;
    final Map<String, dynamic> entry =
    request['entry'] as Map<String, dynamic>;

    final String type = (entry['type'] ?? 'Rent').toString();
    final int amount = _readAmount(entry, ['amount']);
    final String month = (entry['month'] ?? _selectedMonth).toString();

    final Map<String, int> amounts = _getPaymentAmounts(resident, month);
    final int due =
    type == 'Rent' ? amounts['rentDue']! : amounts['depositFullDue']!;

    if (amount > due) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'This request is more than the pending ${_formatAmount(due)}. '
                'Please reject it.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final int? paymentId = _toInt(
      entry['backendPaymentId'] ?? entry['id'],
    );

    if (paymentId == null || paymentId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment request ID is missing. Please refresh.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    try {
      final response = await ApiService.updatePaymentStatus(
        paymentId: paymentId,
        status: 'paid',
      );

      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'Unable to confirm payment.');
      }

      _applyPaymentToTotals(resident, type, amount, month);
      resident['paymentDate'] = (entry['date'] ?? _currentDate()).toString();

      final List<Map<String, dynamic>> history = _readHistory(resident);
      final int index = history.indexWhere(
            (item) => item['id'].toString() == entry['id'].toString(),
      );

      if (index != -1) {
        history[index]['status'] = 'confirmed';
        history[index]['confirmedOn'] = _currentDate();
      }

      resident['paymentHistory'] = history;

      if (!mounted) return;

      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_formatAmount(amount)} $type payment confirmed.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to confirm payment: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  // REJECT A PAYMENT REQUEST (WITH A REASON)
  Future<void> _rejectRequest(Map<String, dynamic> request) async {
    final Map<String, dynamic> resident =
    request['resident'] as Map<String, dynamic>;
    final Map<String, dynamic> entry =
    request['entry'] as Map<String, dynamic>;

    final TextEditingController reasonController = TextEditingController();

    try {
      final String? reason = await showDialog<String>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Reject payment request'),
            content: TextField(
              controller: reasonController,
              maxLines: 2,
              decoration: _dialogInputDecoration(
                hint: 'Reason (shown to the resident)',
                icon: Icons.edit_note_rounded,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(
                  dialogContext,
                  reasonController.text.trim(),
                ),
                child: const Text(
                  'Reject',
                  style: TextStyle(color: Colors.redAccent),
                ),
              ),
            ],
          );
        },
      );

      if (!mounted || reason == null) return;

      final int? paymentId = _toInt(
        entry['backendPaymentId'] ?? entry['id'],
      );

      if (paymentId == null || paymentId <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payment request ID is missing. Please refresh.'),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }

      final response = await ApiService.updatePaymentStatus(
        paymentId: paymentId,
        status: 'rejected',
        rejectReason: reason,
      );

      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'Unable to reject payment.');
      }

      final List<Map<String, dynamic>> history = _readHistory(resident);

      final int index = history.indexWhere(
            (item) => item['id'].toString() == entry['id'].toString(),
      );

      if (index != -1) {
        history[index]['status'] = 'rejected';
        history[index]['rejectReason'] = reason;
        history[index]['reviewedOn'] = _currentDate();
      }

      resident['paymentHistory'] = history;

      if (!mounted) return;

      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment request rejected.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to reject payment: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      // Wait until the dialog route has closed before disposing.
      await WidgetsBinding.instance.endOfFrame;

      reasonController.dispose();
    }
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
                : _isOverdue(resident, _selectedMonth)
                ? 'Overdue'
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

            // PAYMENTS SAVED FOR THIS MONTH (CONFIRMED OR REVERSED).
            final List<Map<String, dynamic>> monthEntries = _readHistory(
              resident,
            )
                .where(
                  (entry) =>
              (entry['month'] ?? '').toString() == _selectedMonth &&
                  (entry['status'] == 'confirmed' ||
                      entry['status'] == 'reversed'),
            )
                .toList();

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

                            // DEPOSIT SECTION (ONE-TIME, ONLY WHEN IT APPLIES)
                            if (deposit > 0) ...[
                              _paymentSectionCard(
                                title: 'Security deposit',
                                icon: Icons.account_balance_wallet_outlined,
                                total: deposit,
                                received: depositPaid,
                                pending: currentAmounts['depositDue']!,
                              ),
                              const SizedBox(height: 14),
                            ] else
                              const SizedBox(height: 2),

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

                            // PAYMENTS OF THIS MONTH (WITH REVERSE / UNDO)
                            if (monthEntries.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    _fieldLabel('Payments this month'),
                                    ...monthEntries.reversed.map(
                                          (entry) => _historyEntryTile(
                                        entry,
                                        resident: resident,
                                        pgName: (resident['pgName'] ??
                                            resident['pg_name'] ??
                                            'PG #${resident['pgId'] ?? resident['pg_id'] ?? ''}')
                                            .toString(),
                                        onReverse: () async {
                                          final bool done =
                                          await _reversePayment(
                                            context,
                                            resident,
                                            entry,
                                          );

                                          if (done && mounted) {
                                            setDialogState(() {});
                                          }
                                        },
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

    // THE OWNER CAN PICK THE DATE THE PAYMENT WAS RECEIVED (DEFAULT: TODAY).
    DateTime selectedDate = DateTime.now();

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

              final String paymentDate = _formatDate(selectedDate);

              final DateTime today = DateTime.now();

              final bool isToday = selectedDate.year == today.year &&
                  selectedDate.month == today.month &&
                  selectedDate.day == today.day;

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

                              // PAYMENT DATE (TAP TO CHANGE)
                              _fieldLabel('Payment date'),
                              GestureDetector(
                                onTap: () async {
                                  final DateTime? picked = await showDatePicker(
                                    context: context,
                                    initialDate: selectedDate,
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime.now(),
                                  );

                                  if (picked != null) {
                                    setDialogState(() {
                                      selectedDate = picked;
                                    });
                                  }
                                },
                                child: Container(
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
                                          borderRadius:
                                          BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          isToday ? 'Today' : 'Change',
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primaryBlue,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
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
                                      'date': _formatDate(selectedDate),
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

      final int? residentId = _toInt(
        resident['residentId'] ?? resident['resident_id'] ?? resident['id'],
      );
      final int? pgId = _toInt(resident['pgId'] ?? resident['pg_id']);

      if (residentId == null || pgId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Resident or PG ID is missing. Please refresh residents.',
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }

      try {
        final response = await ApiService.addPayment(
          pgId: pgId,
          residentId: residentId,
          paymentType: _paymentTypeForDatabase(type),
          amount: amount.toString(),
          paymentMethod: _paymentMethodForDatabase(method),
          paymentDate: _databaseDate(date),
          referenceNumber: reference,
          billingMonth: paymentMonth,
        );

        if (response['success'] != true) {
          throw Exception(response['message'] ?? 'Payment could not be saved.');
        }

        final dynamic responseData = response['data'];
        final dynamic rawPaymentId = response['payment_id'] ??
            (responseData is Map
                ? responseData['payment_id'] ?? responseData['id']
                : null);
        final int? savedPaymentId = _toInt(rawPaymentId);

        // GENERATE A UNIQUE RECEIPT NUMBER.
        final String receiptNumber = savedPaymentId != null
            ? 'APG-${savedPaymentId.toString().padLeft(6, '0')}'
            : 'APG-${DateTime.now().millisecondsSinceEpoch}';

// GET RESIDENT AND PG DETAILS.
        final String residentName =
        (resident['name'] ?? 'Resident').toString();

        final String pgName =
        (resident['pgName'] ?? resident['pg_name'] ?? 'PG #$pgId').toString();

        // UPDATE THE ORIGINAL RESIDENT PAYMENT RECORD AFTER API SUCCESS.
        _applyPaymentToTotals(resident, type, amount, paymentMonth);
        resident['paymentDate'] = date;

        final List<Map<String, dynamic>> history = _readHistory(resident);
        history.add({
          'id': savedPaymentId?.toString() ?? _newPaymentId(),
          'backendPaymentId': savedPaymentId,
          'type': type,
          'amount': amount,
          'method': method,
          'transactionReference': reference,
          'date': date,
          'month': paymentMonth,
          'status': 'confirmed',
          'createdBy': 'owner',
          'proofUrl': '',
          'rejectReason': '',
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

        // SHARE PAYMENT RECEIPT AFTER SUCCESSFUL DATABASE INSERT.
        try {
          await PaymentReceiptService.shareReceipt(
            receiptNumber: receiptNumber,
            pgName: pgName,
            residentName: residentName,
            residentId: residentId.toString(),
            paymentType: type,
            amount: amount.toString(),
            paymentMethod: method,
            paymentDate: date,
            paymentMonth: _monthLabel(paymentMonth),
            transactionReference: reference,
            receivedBy: 'Owner',
          );
        } catch (e) {
          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Payment saved, but receipt could not be shared: $e'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unable to save payment: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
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
    final bool isLastMonth = _selectedMonth == _maxMonthKey();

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
            onPressed: isLastMonth ? null : () => _shiftMonth(1),
            icon: Icon(
              Icons.chevron_right_rounded,
              color: isLastMonth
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

  // PENDING REQUESTS SECTION (PAYMENTS REPORTED BY RESIDENTS)
  Widget _buildPendingSection(List<Map<String, dynamic>> requests) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Pending Requests',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${requests.length} to verify',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.orange,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...requests.map((request) => _buildPendingCard(request)),
      ],
    );
  }

  // ONE PENDING REQUEST CARD WITH CONFIRM / REJECT
  Widget _buildPendingCard(Map<String, dynamic> request) {
    final Map<String, dynamic> resident =
    request['resident'] as Map<String, dynamic>;
    final Map<String, dynamic> entry =
    request['entry'] as Map<String, dynamic>;

    final String name = (resident['name'] ?? '').toString();
    final String room = (resident['room'] ?? 'Room not assigned').toString();
    final String type = (entry['type'] ?? 'Rent').toString();
    final String method = (entry['method'] ?? '').toString();
    final String reference =
    (entry['transactionReference'] ?? '').toString();
    final String date = (entry['date'] ?? '').toString();
    final String month = (entry['month'] ?? '').toString();
    final String proofUrl = (entry['proofUrl'] ?? '').toString();
    final int amount = _readAmount(entry, ['amount']);

    final String details = [
      if (month.isNotEmpty) _monthLabel(month),
      type,
      method,
      if (reference.isNotEmpty) reference,
      if (date.isNotEmpty) date,
    ].join(' · ');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.orange.withOpacity(0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? 'Unnamed Resident' : name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      room,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _formatAmount(amount),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            details,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          if (proofUrl.isNotEmpty) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _showPaymentProof(proofUrl),
                icon: const Icon(Icons.image_outlined, size: 18),
                label: const Text('View Payment Screenshot'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryBlue,
                  side: const BorderSide(color: AppColors.primaryBlue),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _rejectRequest(request),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(color: Colors.redAccent),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Reject',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _confirmRequest(request),
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: Colors.green,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Confirm',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // PAYMENT REMINDER
  // ------------------------------------------------------------
  final Set<String> _remindedKeys = {};
  final Set<String> _sendingKeys = {};

  String _reminderKey(Map<String, dynamic> resident) {
    final dynamic id =
        resident['residentId'] ?? resident['resident_id'] ?? resident['id'];
    return '$id-$_selectedMonth';
  }

  Future<void> _sendReminder(Map<String, dynamic> resident) async {
    final String key = _reminderKey(resident);
    if (_sendingKeys.contains(key) || _remindedKeys.contains(key)) return;

    final int? residentId = _toInt(
      resident['residentId'] ?? resident['resident_id'] ?? resident['id'],
    );
    final int? pgId = _toInt(resident['pgId'] ?? resident['pg_id']);
    final int dueAmount = _readAmount(resident, ['dueAmount']);

    if (residentId == null || pgId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Resident or PG ID is missing. Please refresh.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _sendingKeys.add(key));

    try {
      final response = await ApiService.sendPaymentReminder(
        pgId: pgId,
        residentId: residentId,
        billingMonth: _selectedMonth,
        amount: dueAmount,
      );

      if (!mounted) return;

      if (response['success'] == true) {
        _remindedKeys.add(key);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text((response['message'] ?? 'Reminder sent').toString()),
          backgroundColor:
          response['success'] == true ? Colors.green : Colors.orange,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to send reminder: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _sendingKeys.remove(key));
    }
  }

  Widget _buildReminderButton(Map<String, dynamic> resident) {
    final String key = _reminderKey(resident);
    final bool sending = _sendingKeys.contains(key);
    final bool sent = _remindedKeys.contains(key);

    return GestureDetector(
      onTap: (sending || sent) ? null : () => _sendReminder(resident),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: sent
              ? const Color(0xFFE7F7EF)
              : AppColors.primaryBlue.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: sent
                ? Colors.green.withOpacity(0.3)
                : AppColors.primaryBlue.withOpacity(0.25),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (sending)
              const SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(
                sent
                    ? Icons.check_rounded
                    : Icons.notifications_active_outlined,
                size: 13,
                color: sent ? Colors.green : AppColors.primaryBlue,
              ),
            const SizedBox(width: 4),
            Text(
              sent ? 'Sent' : 'Remind',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: sent ? Colors.green : AppColors.primaryBlue,
              ),
            ),
          ],
        ),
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
                            child: _residentPhoto(
                              photoPath,
                              50,
                              Center(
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
                            const SizedBox(height: 6),
                            if (!isPaid) _buildReminderButton(resident),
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
    final List<Map<String, dynamic>> pendingRequests = _pendingRequests;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: widget.onMenuPressed,
          icon: const Icon(
            Icons.menu_rounded,
            color: AppColors.white,
            size: 25,
          ),
          tooltip: 'Open menu',
        ),
        centerTitle: false,
        titleSpacing: 0,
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
                    if (pendingRequests.isNotEmpty) ...[
                      _buildPendingSection(pendingRequests),
                      const SizedBox(height: 10),
                    ],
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