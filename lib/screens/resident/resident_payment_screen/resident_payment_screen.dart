import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/network/api_service.dart';
import 'package:apna_pg/services/resident_data_service.dart';

class ResidentPaymentScreen extends StatefulWidget {
  const ResidentPaymentScreen({super.key, this.residentIndex = 0});

  final int residentIndex;

  @override
  State<ResidentPaymentScreen> createState() =>
      _ResidentPaymentScreenState();
}

class _ResidentPaymentScreenState extends State<ResidentPaymentScreen> {
  static const Color primaryBlue = AppColors.primaryBlue;
  static const Color darkBlue = Color(0xFF043F84);
  static const Color backgroundColor = AppColors.background;
  static const Color textColor = AppColors.textPrimary;
  static const Color secondaryTextColor = AppColors.textSecondary;
  static const Color borderColor = AppColors.border;

  static const Color _pendingColor = Color(0xFFEA8A00);
  static const Color _paidColor = Color(0xFF15803D);
  static const Color _redColor = Color(0xFFDC2626);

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

  static const List<String> _paymentMethods = [
    'Cash',
    'UPI',
    'Bank Transfer',
    'Card',
    'Other',
  ];

  static const int _advanceMonths = 3;

  final ImagePicker _imagePicker = ImagePicker();

  String _selectedMonth = _monthKey(DateTime.now());

  Map<String, dynamic>? _paymentResident;
  bool _isLoading = true;
  String? _loadError;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadPaymentSummary();
  }

  // ---------------------------------------------------------------------------
  // PAYMENT SCREENSHOT PICKER
  // ---------------------------------------------------------------------------

  Future<XFile?> _pickPaymentProof() async {
    try {
      return await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
    } catch (e) {
      if (!mounted) return null;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to select image: $e'),
          backgroundColor: Colors.red,
        ),
      );

      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // API INTEGRATION
  // ---------------------------------------------------------------------------

  Future<void> _loadPaymentSummary() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final response = await ApiService.getMyPaymentSummary(
        billingMonth: _selectedMonth,
      );

      if (!mounted) return;

      final dynamic rawData = response['data'];

      if (response['success'] != true || rawData is! Map) {
        throw Exception(
          response['message'] ?? 'Unable to load payment details.',
        );
      }

      final Map<String, dynamic> data =
      Map<String, dynamic>.from(rawData);

      final dynamic rawResident = data['resident'];

      if (rawResident is! Map) {
        throw Exception('Resident details were not found.');
      }

      final Map<String, dynamic> apiResident =
      Map<String, dynamic>.from(rawResident);

      final dynamic rawRent = data['rent'];
      final dynamic rawDeposit = data['security_deposit'];
      final dynamic rawHistory = data['payment_history'];

      final Map<String, dynamic> rent = rawRent is Map
          ? Map<String, dynamic>.from(rawRent)
          : {};

      final Map<String, dynamic> deposit = rawDeposit is Map
          ? Map<String, dynamic>.from(rawDeposit)
          : {};

      // Preserve locally available owner payment details, if present.
      final Map<String, dynamic> resident = {};

      final int index = widget.residentIndex;

      if (index >= 0 && index < ResidentDataService.residents.length) {
        resident.addAll(ResidentDataService.residents[index]);
      }

      // API values take priority over local values.
      resident.addAll(apiResident);

      resident['pgId'] = apiResident['pg_id'] ?? apiResident['pgId'];

      resident['name'] =
          apiResident['full_name'] ?? apiResident['name'] ?? '';

      resident['rent'] = rent['monthly_rent'] ?? 0;
      resident['monthlyRent'] = rent['monthly_rent'] ?? 0;

      resident['rentPaidByMonth'] = {
        _selectedMonth: rent['paid'] ?? 0,
      };

      resident['deposit'] = deposit['total_amount'] ?? 0;
      resident['depositAmount'] = deposit['total_amount'] ?? 0;
      resident['depositPaid'] = deposit['paid'] ?? 0;

      // Convert database payment history into the format used by this screen.
      final List<Map<String, dynamic>> history = [];

      if (rawHistory is List) {
        for (final dynamic item in rawHistory) {
          if (item is! Map) continue;

          final Map<String, dynamic> payment =
          Map<String, dynamic>.from(item);

          final String paymentType =
          (payment['payment_type'] ?? '').toString();

          final String paymentMethod =
          (payment['payment_method'] ?? '').toString();

          final String databaseStatus =
          (payment['status'] ?? 'pending').toString();

          String displayType;

          switch (paymentType) {
            case 'rent':
              displayType = 'Rent';
              break;
            case 'security_deposit':
              displayType = 'Deposit';
              break;
            default:
              displayType = 'Other';
          }

          String displayMethod;

          switch (paymentMethod) {
            case 'bank_transfer':
              displayMethod = 'Bank Transfer';
              break;
            case 'upi':
              displayMethod = 'UPI';
              break;
            case 'cash':
              displayMethod = 'Cash';
              break;
            case 'card':
              displayMethod = 'Card';
              break;
            default:
              displayMethod = 'Other';
          }

          final String displayStatus =
          databaseStatus == 'paid' ? 'confirmed' : databaseStatus;

          String formattedDate =
          (payment['payment_date'] ?? '').toString();

          final DateTime? parsedDate =
          DateTime.tryParse(formattedDate);

          if (parsedDate != null) {
            formattedDate = _formatDate(parsedDate);
          }

          history.add({
            'id': (payment['id'] ?? '').toString(),
            'type': displayType,
            'amount': payment['amount'] ?? 0,
            'method': displayMethod,
            'transactionReference':
            payment['reference_number'] ?? '',
            'date': formattedDate,
            'month': payment['billing_month'] ?? '',
            'status': displayStatus,
            'rejectReason': payment['reject_reason'] ?? '',
          });
        }
      }

      resident['paymentHistory'] = history;

      if (!mounted) return;

      setState(() {
        _paymentResident = resident;
        _isLoading = false;
        _loadError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _loadError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _submitPayment({
    required Map<String, dynamic> result,
    required String paymentMonth,
    required DateTime selectedDate,
  }) async {
    if (_isSubmitting) return;

    final dynamic rawPgId =
        _paymentResident?['pg_id'] ?? _paymentResident?['pgId'];

    final int? pgId = int.tryParse(rawPgId?.toString() ?? '');

    if (pgId == null || pgId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'PG ID is missing. Please contact your PG owner.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final String selectedType = result['type'].toString();

    final String paymentType =
    selectedType == 'Rent' ? 'rent' : 'security_deposit';

    final String selectedMethod = result['method'].toString();

    final String paymentMethod =
    selectedMethod.toLowerCase().replaceAll(' ', '_');

    final String paymentDate =
        '${selectedDate.year}-'
        '${selectedDate.month.toString().padLeft(2, '0')}-'
        '${selectedDate.day.toString().padLeft(2, '0')}';

    setState(() {
      _isSubmitting = true;
    });

    try {
      final response = await ApiService.submitPaymentRequest(
        pgId: pgId,
        paymentType: paymentType,
        amount: result['amount'].toString(),
        paymentMethod: paymentMethod,
        paymentDate: paymentDate,
        referenceNumber: result['reference'].toString(),
        billingMonth: paymentType == 'rent' ? paymentMonth : '',
        proofPath: result['proofPath']?.toString() ?? '',
      );

      if (!mounted) return;

      if (response['success'] == true) {
        await _loadPaymentSummary();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Payment sent. Waiting for the owner to verify it.',
            ),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response['message']?.toString() ??
                  'Unable to submit payment.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  // ---------------------------------------------------------------------------
  // STYLE HELPERS
  // ---------------------------------------------------------------------------

  List<BoxShadow> get _cardShadow => [
    BoxShadow(
      color: primaryBlue.withValues(alpha: 0.07),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];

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
        return Icons.receipt_outlined;
    }
  }

  // ---------------------------------------------------------------------------
  // MONTH HELPERS
  // ---------------------------------------------------------------------------

  static String _monthKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}';
  }

  String _maxMonthKey() {
    final DateTime now = DateTime.now();

    return _monthKey(
      DateTime(now.year, now.month + _advanceMonths),
    );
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

    if (newKey.compareTo(_maxMonthKey()) > 0) return;

    final Map<String, dynamic>? resident = _resident;

    if (resident != null) {
      final String joined =
          _joinedMonth(resident) ?? _monthKey(DateTime.now());

      if (newKey.compareTo(joined) < 0) return;
    }

    setState(() {
      _selectedMonth = newKey;
    });

    _loadPaymentSummary();
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _ordinal(int day) {
    if (day >= 11 && day <= 13) return '${day}th';

    switch (day % 10) {
      case 1:
        return '${day}st';
      case 2:
        return '${day}nd';
      case 3:
        return '${day}rd';
      default:
        return '${day}th';
    }
  }

  String _formatAmount(int amount) {
    return '₹${amount.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match.group(1)},',
    )}';
  }

  // ---------------------------------------------------------------------------
  // RESIDENT DATA
  // ---------------------------------------------------------------------------

  Map<String, dynamic>? get _resident => _paymentResident;

  int _readAmount(Map<String, dynamic> data, List<String> keys) {
    for (final key in keys) {
      final value = data[key];

      if (value is num) {
        return value.toInt();
      }

      if (value != null) {
        final parsed = double.tryParse(
          value
              .toString()
              .replaceAll(',', '')
              .replaceAll('₹', '')
              .trim(),
        );

        if (parsed != null) {
          return parsed.toInt();
        }
      }
    }

    return 0;
  }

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

      if (RegExp(r'^\d{4}-\d{2}$').hasMatch(text)) {
        return text;
      }

      final DateTime? isoDate = DateTime.tryParse(text);

      if (isoDate != null) {
        return _monthKey(isoDate);
      }

      final List<String> parts = text.split(RegExp(r'[/\-.]'));

      if (parts.length == 3) {
        final int? first = int.tryParse(parts[0].trim());
        final int? second = int.tryParse(parts[1].trim());
        final int? third = int.tryParse(parts[2].trim());

        if (first != null && second != null && third != null) {
          final int year =
          parts[0].trim().length == 4 ? first : third;

          final int month = second;

          if (month >= 1 && month <= 12) {
            return _monthKey(DateTime(year, month));
          }
        }
      }
    }

    return null;
  }

  int _rentForMonth(
      Map<String, dynamic> resident,
      String monthKey,
      ) {
    final dynamic byMonth = resident['rentByMonth'];

    if (byMonth is Map && byMonth[monthKey] != null) {
      final int saved = _readAmount(
        Map<String, dynamic>.from(byMonth),
        [monthKey],
      );

      if (saved > 0) return saved;
    }

    return _readAmount(
      resident,
      ['rent', 'monthlyRent', 'rentAmount'],
    );
  }

  int _readRentPaid(
      Map<String, dynamic> resident,
      String monthKey,
      ) {
    final dynamic byMonth = resident['rentPaidByMonth'];

    if (byMonth is Map && byMonth.isNotEmpty) {
      return _readAmount(
        Map<String, dynamic>.from(byMonth),
        [monthKey],
      );
    }

    if (monthKey != _monthKey(DateTime.now())) return 0;

    return _readAmount(
      resident,
      ['rentPaid', 'paidRent', 'paidAmount'],
    );
  }

  bool _depositApplies(
      Map<String, dynamic> resident,
      String monthKey,
      int deposit,
      int depositPaid,
      ) {
    if (deposit <= 0) return false;

    final String joined =
        _joinedMonth(resident) ?? _monthKey(DateTime.now());

    if (monthKey == joined) return true;

    return monthKey == _monthKey(DateTime.now()) &&
        depositPaid < deposit;
  }

  int _readDueDay(Map<String, dynamic> resident) {
    final int day = _readAmount(resident, ['dueDay']);

    return day >= 1 && day <= 28 ? day : 5;
  }

  bool _isOverdue(
      Map<String, dynamic> resident,
      String monthKey,
      ) {
    final DateTime now = DateTime.now();
    final int compare = monthKey.compareTo(_monthKey(now));

    if (compare < 0) return true;
    if (compare > 0) return false;

    return now.day > _readDueDay(resident);
  }

  List<Map<String, dynamic>> _readHistory(
      Map<String, dynamic> resident,
      ) {
    final List<Map<String, dynamic>> history = [];
    final dynamic raw = resident['paymentHistory'];

    if (raw is List) {
      for (int i = 0; i < raw.length; i++) {
        final dynamic item = raw[i];

        if (item is Map) {
          final Map<String, dynamic> entry =
          Map<String, dynamic>.from(item);

          entry['id'] = (entry['id'] ?? 'legacy_$i').toString();
          entry['status'] =
              (entry['status'] ?? 'confirmed').toString();

          history.add(entry);
        }
      }
    }

    return history;
  }

  Map<String, int> _getAmounts(
      Map<String, dynamic> resident,
      String month,
      ) {
    final int rent = _rentForMonth(resident, month);

    final int fullDeposit = _readAmount(
      resident,
      ['deposit', 'depositAmount'],
    );

    final int fullDepositPaid = _readAmount(
      resident,
      ['depositPaid', 'paidDeposit'],
    );

    final bool depositApplies = _depositApplies(
      resident,
      month,
      fullDeposit,
      fullDepositPaid,
    );

    final int deposit = depositApplies ? fullDeposit : 0;
    final int depositPaid = depositApplies ? fullDepositPaid : 0;

    final int rentPaid = _readRentPaid(resident, month);

    final int total = rent + deposit;
    final int totalPaid = rentPaid + depositPaid;

    return {
      'rent': rent,
      'rentPaid': rentPaid,
      'rentDue': rent > rentPaid ? rent - rentPaid : 0,
      'deposit': deposit,
      'depositPaid': depositPaid,
      'depositDue': deposit > depositPaid ? deposit - depositPaid : 0,
      'fullDeposit': fullDeposit,
      'fullDepositPaid': fullDepositPaid,
      'fullDepositDue':
      fullDeposit > fullDepositPaid
          ? fullDeposit - fullDepositPaid
          : 0,
      'total': total,
      'totalPaid': totalPaid,
      'due': total > totalPaid ? total - totalPaid : 0,
    };
  }

  int _pendingSum(
      Map<String, dynamic> resident,
      String type, {
        String? month,
      }) {
    int sum = 0;

    for (final Map<String, dynamic> entry in _readHistory(resident)) {
      if (entry['status'] != 'pending') continue;
      if ((entry['type'] ?? 'Rent').toString() != type) continue;

      if (month != null &&
          (entry['month'] ?? '').toString() != month) {
        continue;
      }

      sum += _readAmount(entry, ['amount']);
    }

    return sum;
  }

  int _payable(
      Map<String, dynamic> resident,
      String type,
      String month,
      ) {
    final Map<String, int> amounts = _getAmounts(resident, month);

    if (type == 'Rent') {
      final int left =
          amounts['rentDue']! -
              _pendingSum(resident, 'Rent', month: month);

      return left > 0 ? left : 0;
    }

    final int left =
        amounts['fullDepositDue']! -
            _pendingSum(resident, 'Deposit');

    return left > 0 ? left : 0;
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic>? resident = _resident;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF5F9FF),
            Color(0xFFF8FAFC),
            Color(0xFFEAF3FF),
          ],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 28),
              _buildWelcomeSection(),
              const SizedBox(height: 22),
              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(
                      color: primaryBlue,
                    ),
                  ),
                )
              else if (_loadError != null)
                _buildErrorCard()
              else if (resident == null)
                  _buildNoRecordCard()
                else ...[
                    _buildMonthSelector(),
                    const SizedBox(height: 16),
                    _buildOutstandingCard(resident),
                    const SizedBox(height: 14),
                    _buildPayButton(resident),
                    const SizedBox(height: 26),
                    _buildSectionTitle(
                      'Payment Overview',
                      'Your rent summary for ${_monthLabel(_selectedMonth)}',
                    ),
                    const SizedBox(height: 14),
                    _buildPaymentOverview(resident),
                    if (_getAmounts(
                      resident,
                      _selectedMonth,
                    )['fullDeposit']! >
                        0 ||
                        _depositEntries(resident).isNotEmpty) ...[
                      const SizedBox(height: 28),
                      _buildSectionTitle(
                        'Security Deposit',
                        'One-time payment, separate from monthly rent',
                      ),
                      const SizedBox(height: 14),
                      _buildDepositSection(resident),
                    ],
                    const SizedBox(height: 28),
                    _buildSectionTitle(
                      'Payment History',
                      'Rent payments for ${_monthLabel(_selectedMonth)}',
                    ),
                    const SizedBox(height: 14),
                    _buildPaymentHistory(resident),
                  ],
              const SizedBox(height: 24),
              _buildHelpCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: _cardShadow,
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: _redColor,
            size: 36,
          ),
          const SizedBox(height: 10),
          Text(
            _loadError ?? 'Unable to load payment details.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: secondaryTextColor,
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: _loadPaymentSummary,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryBlue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [primaryBlue, darkBlue],
            ),
            borderRadius: BorderRadius.circular(17),
            boxShadow: [
              BoxShadow(
                color: primaryBlue.withValues(alpha: 0.28),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.account_balance_wallet_outlined,
            color: Colors.white,
            size: 26,
          ),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Payments',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Manage your rent payments',
                style: TextStyle(
                  fontSize: 13,
                  color: secondaryTextColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeSection() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Details',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Keep track of your rent, dues and payment history.',
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            color: secondaryTextColor,
          ),
        ),
      ],
    );
  }

  Widget _buildNoRecordCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: _cardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: primaryBlue.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.info_outline_rounded,
              color: primaryBlue,
              size: 23,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 2),
              child: Text(
                'Your payment details are not available yet. Please contact your PG owner.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: secondaryTextColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthSelector() {
    final bool isLastMonth = _selectedMonth == _maxMonthKey();

    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: _cardShadow,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => _shiftMonth(-1),
            icon: const Icon(
              Icons.chevron_left_rounded,
              color: primaryBlue,
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.calendar_month_rounded,
                  color: primaryBlue,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  _monthLabel(_selectedMonth),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: isLastMonth ? null : () => _shiftMonth(1),
            icon: Icon(
              Icons.chevron_right_rounded,
              color: isLastMonth ? Colors.grey.shade400 : primaryBlue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutstandingCard(Map<String, dynamic> resident) {
    final Map<String, int> amounts =
    _getAmounts(resident, _selectedMonth);

    final int due = amounts['due']!;
    final int total = amounts['total']!;
    final int totalPaid = amounts['totalPaid']!;

    final bool hasPending = _readHistory(resident).any(
          (entry) =>
      entry['status'] == 'pending' &&
          (entry['month'] ?? '').toString() == _selectedMonth,
    );

    final String status = due == 0 && total > 0
        ? 'Paid'
        : hasPending
        ? 'Pending verification'
        : _isOverdue(resident, _selectedMonth)
        ? 'Overdue'
        : totalPaid > 0
        ? 'Partial'
        : 'Unpaid';

    final Color statusDot = status == 'Paid'
        ? const Color(0xFF4ADE80)
        : status == 'Pending verification'
        ? const Color(0xFFFBBF24)
        : status == 'Overdue'
        ? const Color(0xFFF87171)
        : status == 'Partial'
        ? const Color(0xFF60A5FA)
        : Colors.white;

    final double progress =
    total > 0 ? (totalPaid / total).clamp(0.0, 1.0).toDouble() : 0.0;

    final String dueText =
        'Due date: ${_ordinal(_readDueDay(resident))} of every month';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryBlue, darkBlue],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withValues(alpha: 0.28),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            Positioned(
              top: -40,
              right: -30,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.07),
                ),
              ),
            ),
            Positioned(
              bottom: -50,
              left: -40,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.receipt_long_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Outstanding Balance',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.88),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    _formatAmount(due),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    due == 0
                        ? 'No dues for ${_monthLabel(_selectedMonth)}'
                        : 'Amount due for ${_monthLabel(_selectedMonth)}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 12,
                    ),
                  ),
                  if (total > 0) ...[
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 7,
                        backgroundColor:
                        Colors.white.withValues(alpha: 0.18),
                        valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Paid ${_formatAmount(totalPaid)} of ${_formatAmount(total)}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Divider(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_rounded,
                        color: Colors.white,
                        size: 19,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          dueText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: statusDot,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              status,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPayButton(Map<String, dynamic> resident) {
    final int rentPayable =
    _payable(resident, 'Rent', _selectedMonth);

    final int depositPayable =
    _payable(resident, 'Deposit', _selectedMonth);

    final bool canPay =
        rentPayable > 0 || depositPayable > 0;

    final bool hasPending = _readHistory(resident).any(
          (entry) => entry['status'] == 'pending',
    );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: canPay
            ? [
          BoxShadow(
            color: primaryBlue.withValues(alpha: 0.30),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ]
            : null,
      ),
      child: ElevatedButton.icon(
        onPressed: canPay && !_isSubmitting
            ? () => _showPayDialog(resident)
            : null,
        icon: _isSubmitting
            ? const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        )
            : Icon(
          canPay
              ? Icons.payments_outlined
              : Icons.check_circle_rounded,
        ),
        label: Text(
          _isSubmitting
              ? 'Submitting...'
              : canPay
              ? "Pay / I've Paid"
              : hasPending
              ? 'Waiting for owner to verify'
              : 'No payment due',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.shade200,
          disabledForegroundColor: Colors.grey.shade600,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 4,
          height: 38,
          margin: const EdgeInsets.only(top: 1),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [primaryBlue, darkBlue],
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: secondaryTextColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentOverview(Map<String, dynamic> resident) {
    final Map<String, int> amounts =
    _getAmounts(resident, _selectedMonth);

    return Row(
      children: [
        Expanded(
          child: _buildOverviewCard(
            icon: Icons.payments_outlined,
            title: 'Monthly Rent',
            amount: _formatAmount(amounts['rent']!),
            iconColor: primaryBlue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildOverviewCard(
            icon: Icons.check_circle_outline_rounded,
            title: 'Paid Amount',
            amount: _formatAmount(amounts['rentPaid']!),
            iconColor: const Color(0xFF15803D),
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewCard({
    required IconData icon,
    required String title,
    required String amount,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
        boxShadow: _cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  iconColor.withValues(alpha: 0.16),
                  iconColor.withValues(alpha: 0.06),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 23,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: secondaryTextColor,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 7),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: const TextStyle(
                color: textColor,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _depositEntries(
      Map<String, dynamic> resident,
      ) {
    return _readHistory(resident)
        .where(
          (entry) =>
      (entry['type'] ?? 'Rent').toString() == 'Deposit',
    )
        .toList()
        .reversed
        .toList();
  }

  Widget _buildDepositSection(Map<String, dynamic> resident) {
    final Map<String, int> amounts =
    _getAmounts(resident, _selectedMonth);

    final List<Map<String, dynamic>> entries =
    _depositEntries(resident);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildOverviewCard(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Security Deposit',
                amount: _formatAmount(amounts['fullDeposit']!),
                iconColor: primaryBlue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildOverviewCard(
                icon: Icons.check_circle_outline_rounded,
                title: 'Deposit Paid',
                amount: _formatAmount(amounts['fullDepositPaid']!),
                iconColor: const Color(0xFF15803D),
              ),
            ),
          ],
        ),
        if (entries.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildEntriesCard(entries),
        ],
      ],
    );
  }

  Widget _buildPaymentHistory(Map<String, dynamic> resident) {
    final List<Map<String, dynamic>> entries =
    _readHistory(resident)
        .where(
          (entry) =>
      (entry['type'] ?? 'Rent').toString() == 'Rent' &&
          (entry['month'] ?? '').toString() == _selectedMonth,
    )
        .toList()
        .reversed
        .toList();

    if (entries.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 26,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: borderColor),
          boxShadow: _cardShadow,
        ),
        child: Column(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: primaryBlue.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.history_rounded,
                color: primaryBlue,
                size: 27,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'No rent payments for ${_monthLabel(_selectedMonth)} yet.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: secondaryTextColor,
              ),
            ),
          ],
        ),
      );
    }

    return _buildEntriesCard(entries);
  }

  Widget _buildEntriesCard(List<Map<String, dynamic>> entries) {
    final List<Widget> children = [];

    for (int i = 0; i < entries.length; i++) {
      if (i > 0) {
        children.add(
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1, color: borderColor),
          ),
        );
      }

      children.add(_buildPaymentItemFromEntry(entries[i]));
    }

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
        boxShadow: _cardShadow,
      ),
      child: Column(children: children),
    );
  }

  Widget _buildPaymentItemFromEntry(
      Map<String, dynamic> entry,
      ) {
    final String type = (entry['type'] ?? 'Rent').toString();
    final String status =
    (entry['status'] ?? 'confirmed').toString();

    final String reason =
    (entry['rejectReason'] ?? '').toString();

    return _buildPaymentItem(
      title: type == 'Rent'
          ? 'Monthly Rent'
          : type == 'Deposit'
          ? 'Security Deposit'
          : 'Other Payment',
      date: (entry['date'] ?? '').toString(),
      amount: _formatAmount(_readAmount(entry, ['amount'])),
      method: (entry['method'] ?? '').toString(),
      status: status,
      note: status == 'rejected' && reason.isNotEmpty
          ? 'Reason: $reason'
          : '',
    );
  }

  Widget _buildPaymentItem({
    required String title,
    required String date,
    required String amount,
    required String method,
    required String status,
    String note = '',
  }) {
    final String label = status == 'confirmed'
        ? 'Paid'
        : status == 'pending'
        ? 'Pending verification'
        : status == 'rejected'
        ? 'Rejected'
        : 'Reversed';

    final Color badgeText = status == 'confirmed'
        ? _paidColor
        : status == 'pending'
        ? _pendingColor
        : status == 'rejected'
        ? _redColor
        : secondaryTextColor;

    final Color badgeBackground = status == 'confirmed'
        ? const Color(0xFFDCFCE7)
        : status == 'pending'
        ? const Color(0xFFFFF4E5)
        : status == 'rejected'
        ? const Color(0xFFFFEEEE)
        : const Color(0xFFF1F5F9);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                primaryBlue.withValues(alpha: 0.16),
                primaryBlue.withValues(alpha: 0.06),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            _methodIcon(method),
            color: primaryBlue,
            size: 23,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: textColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 11,
                    color: secondaryTextColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    date,
                    style: const TextStyle(
                      color: secondaryTextColor,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                method,
                style: const TextStyle(
                  color: secondaryTextColor,
                  fontSize: 11,
                ),
              ),
              if (note.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  note,
                  style: const TextStyle(
                    color: _redColor,
                    fontSize: 11,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              amount,
              style: TextStyle(
                color: status == 'reversed'
                    ? secondaryTextColor
                    : textColor,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                decoration: status == 'reversed'
                    ? TextDecoration.lineThrough
                    : null,
              ),
            ),
            const SizedBox(height: 7),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: badgeBackground,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                label,
                style: TextStyle(
                  color: badgeText,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHelpCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEAF3FF), Color(0xFFDCEBFF)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: primaryBlue.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: _cardShadow,
            ),
            child: const Icon(
              Icons.support_agent_rounded,
              color: primaryBlue,
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Payment Support',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'If you have questions about your rent or payments, contact your PG owner.',
                  style: TextStyle(
                    color: secondaryTextColor,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // "I'VE PAID" DIALOG
  // ---------------------------------------------------------------------------

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    String? helper,
  }) {
    return InputDecoration(
      hintText: hint,
      helperText: helper,
      helperMaxLines: 2,
      hintStyle: const TextStyle(
        fontSize: 13,
        color: AppColors.textLight,
      ),
      prefixIcon: Icon(
        icon,
        color: primaryBlue,
        size: 20,
      ),
      filled: true,
      fillColor: backgroundColor,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: primaryBlue,
          width: 1.6,
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildOwnerPayDetails(
      BuildContext dialogContext,
      Map<String, dynamic> resident,
      ) {
    final String upi =
    (resident['ownerUpiId'] ?? '').toString().trim();

    final String bank =
    (resident['ownerBankDetails'] ?? '').toString().trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: primaryBlue.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: primaryBlue.withValues(alpha: 0.14),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PAY TO YOUR PG OWNER',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: secondaryTextColor,
            ),
          ),
          const SizedBox(height: 8),
          if (upi.isEmpty && bank.isEmpty)
            const Text(
              'Ask your PG owner for their UPI ID or bank details, pay '
                  'them, then enter the payment below.',
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: secondaryTextColor,
              ),
            ),
          if (upi.isNotEmpty)
            Row(
              children: [
                const Icon(
                  Icons.qr_code_2_rounded,
                  size: 18,
                  color: primaryBlue,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    upi,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: upi));

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('UPI ID copied.'),
                      ),
                    );
                  },
                  child: const Icon(
                    Icons.copy_rounded,
                    size: 18,
                    color: primaryBlue,
                  ),
                ),
              ],
            ),
          if (bank.isNotEmpty) ...[
            if (upi.isNotEmpty) const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.account_balance_outlined,
                  size: 18,
                  color: primaryBlue,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    bank,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      color: textColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // PAYMENT PROOF SECTION
  // ---------------------------------------------------------------------------

  Widget _buildPaymentProofSection({
    required XFile? selectedProof,
    required Function(XFile?) onProofChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Payment screenshot (optional)'),
        if (selectedProof != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.file(
              File(selectedProof.path),
              width: double.infinity,
              height: 170,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: double.infinity,
                  height: 100,
                  alignment: Alignment.center,
                  color: backgroundColor,
                  child: const Text(
                    'Unable to preview selected image.',
                    style: TextStyle(
                      color: secondaryTextColor,
                      fontSize: 12,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final XFile? image = await _pickPaymentProof();

                    if (image != null) {
                      onProofChanged(image);
                    }
                  },
                  icon: const Icon(Icons.edit_outlined, size: 17),
                  label: const Text('Change image'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primaryBlue,
                    side: const BorderSide(color: primaryBlue),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                onPressed: () {
                  onProofChanged(null);
                },
                tooltip: 'Remove image',
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFFFEEEE),
                  foregroundColor: _redColor,
                ),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
        ] else
          InkWell(
            onTap: () async {
              final XFile? image = await _pickPaymentProof();

              if (image != null) {
                onProofChanged(image);
              }
            },
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 18,
              ),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: borderColor,
                  style: BorderStyle.solid,
                ),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.cloud_upload_outlined,
                    color: primaryBlue,
                    size: 30,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Upload payment screenshot',
                    style: TextStyle(
                      color: primaryBlue,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Choose an image from your gallery',
                    style: TextStyle(
                      color: secondaryTextColor,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _showPayDialog(
      Map<String, dynamic> resident,
      ) async {
    if (!mounted || _isSubmitting) return;

    final String paymentMonth = _selectedMonth;

    final int rentPayable =
    _payable(resident, 'Rent', paymentMonth);

    final int depositPayable =
    _payable(resident, 'Deposit', paymentMonth);

    if (rentPayable <= 0 && depositPayable <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No payment is due right now.'),
        ),
      );
      return;
    }

    final List<String> paymentTypes = [
      if (rentPayable > 0) 'Rent',
      if (depositPayable > 0) 'Deposit',
    ];

    String selectedType = paymentTypes.first;
    String selectedMethod = 'UPI';
    DateTime selectedDate = DateTime.now();

    XFile? selectedProof;

    final TextEditingController amountController =
    TextEditingController();

    final TextEditingController referenceController =
    TextEditingController();

    Map<String, dynamic>? result;

    try {
      result = await showDialog<Map<String, dynamic>>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          String? errorMessage;

          return StatefulBuilder(
            builder: (context, setDialogState) {
              final int selectedPayable =
              selectedType == 'Rent'
                  ? rentPayable
                  : depositPayable;

              return Dialog(
                backgroundColor: Colors.white,
                clipBehavior: Clip.antiAlias,
                insetPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(
                          18,
                          16,
                          8,
                          16,
                        ),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [primaryBlue, darkBlue],
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "I've Paid",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    _monthLabel(paymentMonth),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white.withValues(
                                        alpha: 0.85,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext),
                              icon: const Icon(
                                Icons.close_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(
                            18,
                            18,
                            18,
                            8,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              _buildOwnerPayDetails(
                                dialogContext,
                                resident,
                              ),
                              const SizedBox(height: 18),
                              if (paymentTypes.length > 1) ...[
                                _fieldLabel('Payment for'),
                                Wrap(
                                  spacing: 8,
                                  children: paymentTypes.map((type) {
                                    final bool isSelected =
                                        selectedType == type;

                                    return ChoiceChip(
                                      label: Text(
                                        type == 'Rent'
                                            ? 'Rent (${_formatAmount(rentPayable)})'
                                            : 'Deposit (${_formatAmount(depositPayable)})',
                                      ),
                                      selected: isSelected,
                                      onSelected: (_) {
                                        setDialogState(() {
                                          selectedType = type;
                                          errorMessage = null;
                                        });
                                      },
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 18),
                              ],
                              Row(
                                children: [
                                  Expanded(
                                    child: _fieldLabel('Amount paid'),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      setDialogState(() {
                                        amountController.text =
                                            selectedPayable.toString();

                                        amountController.selection =
                                            TextSelection.collapsed(
                                              offset:
                                              amountController.text.length,
                                            );

                                        errorMessage = null;
                                      });
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.only(
                                        bottom: 8,
                                      ),
                                      padding:
                                      const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: primaryBlue.withValues(
                                          alpha: 0.10,
                                        ),
                                        borderRadius:
                                        BorderRadius.circular(10),
                                      ),
                                      child: const Text(
                                        'Pay full',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: primaryBlue,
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
                                  color: textColor,
                                ),
                                decoration: _inputDecoration(
                                  hint: 'Enter amount',
                                  icon: Icons.currency_rupee_rounded,
                                  helper:
                                  'You can send up to ${_formatAmount(selectedPayable)}',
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
                              _fieldLabel('Payment method'),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _paymentMethods.map((method) {
                                  final bool isSelected =
                                      selectedMethod == method;

                                  return ChoiceChip(
                                    label: Text(method),
                                    selected: isSelected,
                                    onSelected: (_) {
                                      setDialogState(() {
                                        selectedMethod = method;
                                        errorMessage = null;
                                      });
                                    },
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 18),
                              _fieldLabel(
                                selectedMethod == 'UPI' ||
                                    selectedMethod == 'Bank Transfer'
                                    ? 'Transaction ID'
                                    : 'Transaction reference (optional)',
                              ),
                              TextField(
                                controller: referenceController,
                                textCapitalization:
                                TextCapitalization.characters,
                                decoration: _inputDecoration(
                                  hint: 'Enter transaction ID or reference',
                                  icon: Icons.receipt_long_outlined,
                                ),
                                onChanged: (_) {
                                  if (errorMessage != null) {
                                    setDialogState(() {
                                      errorMessage = null;
                                    });
                                  }
                                },
                              ),

                              // PAYMENT SCREENSHOT PICKER
                              const SizedBox(height: 18),
                              _buildPaymentProofSection(
                                selectedProof: selectedProof,
                                onProofChanged: (image) {
                                  setDialogState(() {
                                    selectedProof = image;
                                  });
                                },
                              ),

                              const SizedBox(height: 18),
                              _fieldLabel('Payment date'),
                              GestureDetector(
                                onTap: () async {
                                  final DateTime? picked =
                                  await showDatePicker(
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
                                    color: backgroundColor,
                                    border: Border.all(
                                      color: borderColor,
                                    ),
                                    borderRadius:
                                    BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today_outlined,
                                        size: 18,
                                        color: primaryBlue,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        _formatDate(selectedDate),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: textColor,
                                          fontWeight: FontWeight.w700,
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
                                    borderRadius:
                                    BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.red.withValues(
                                        alpha: 0.25,
                                      ),
                                    ),
                                  ),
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
                              const SizedBox(height: 10),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          18,
                          8,
                          18,
                          18,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: secondaryTextColor,
                                  side: const BorderSide(
                                    color: borderColor,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.circular(14),
                                  ),
                                ),
                                child: const Text(
                                  'Cancel',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  backgroundColor: primaryBlue,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.circular(14),
                                  ),
                                ),
                                onPressed: () {
                                  final int? enteredAmount =
                                  int.tryParse(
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

                                  if (enteredAmount > selectedPayable) {
                                    setDialogState(() {
                                      errorMessage =
                                      'Amount cannot be more than ${_formatAmount(selectedPayable)}.';
                                    });
                                    return;
                                  }

                                  final String reference =
                                  referenceController.text.trim();

                                  if ((selectedMethod == 'UPI' ||
                                      selectedMethod ==
                                          'Bank Transfer') &&
                                      reference.isEmpty) {
                                    setDialogState(() {
                                      errorMessage =
                                      'Please enter the transaction ID so the owner can verify it.';
                                    });
                                    return;
                                  }

                                  Navigator.pop(
                                    dialogContext,
                                    <String, dynamic>{
                                      'type': selectedType,
                                      'amount': enteredAmount,
                                      'method': selectedMethod,
                                      'reference': reference,
                                      'proofPath':
                                      selectedProof?.path ?? '',
                                    },
                                  );
                                },
                                child: const Text(
                                  'Send for Verification',
                                  style: TextStyle(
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
            },
          );
        },
      );

      if (!mounted || result == null) return;

      await _submitPayment(
        result: result,
        paymentMonth: paymentMonth,
        selectedDate: selectedDate,
      );
    } finally {
      await WidgetsBinding.instance.endOfFrame;

      amountController.dispose();
      referenceController.dispose();
    }
  }
}