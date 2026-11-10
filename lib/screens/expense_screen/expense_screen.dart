import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:apna_pg/core/network/api_service.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/screens/expense_screen/add_expense_screen/add_expense_screen.dart';
import 'package:apna_pg/screens/expense_screen/all_expenses_screen/all_expenses_screen.dart';

class ExpenseScreen extends StatefulWidget {
  final int pgId;

  const ExpenseScreen({super.key, required this.pgId});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  DateTime _selectedMonth = DateTime.now();
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'Food & Mess',
    'Utilities',
    'Maintenance',
    'Salary',
    'Groceries',
    'Cleaning',
    'Others',
  ];

  // ============================================================
  // EXPENSES
  // ============================================================

  final List<Expense> _expenses = [];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  // ============================================================
  // LOAD EXPENSES FROM MYSQL
  // ============================================================

  Future<void> _loadExpenses() async {
    if (widget.pgId <= 0) {
      _showMessage('Please select a valid PG.');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final response = await ApiService.getAllExpenses(pgId: widget.pgId);

      if (response['success'] == false) {
        throw Exception(response['message'] ?? 'Unable to load expenses.');
      }

      final dynamic responseData = response['data'];

      dynamic expenseRows;

      if (responseData is List) {
        expenseRows = responseData;
      } else if (responseData is Map) {
        expenseRows =
            responseData['expenses'] ??
            responseData['data'] ??
            responseData['records'];
      }

      expenseRows ??= response['expenses'];

      if (expenseRows is! List) {
        throw Exception('Invalid expenses response from server.');
      }

      final loadedExpenses = expenseRows
          .whereType<Map>()
          .map((item) => _expenseFromJson(Map<String, dynamic>.from(item)))
          .toList();

      if (!mounted) return;

      setState(() {
        _expenses
          ..clear()
          ..addAll(loadedExpenses);
      });
    } catch (e) {
      if (mounted) {
        _showMessage('Failed to load expenses: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // CONVERT DATABASE CATEGORY TO UI CATEGORY
  // ============================================================

  String _getDisplayCategory(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return 'Food & Mess';
      case 'electricity':
      case 'water':
      case 'internet':
        return 'Utilities';
      case 'maintenance':
        return 'Maintenance';
      case 'salary':
        return 'Salary';
      case 'housekeeping':
        return 'Cleaning';
      case 'other':
      default:
        return 'Others';
    }
  }

  // ============================================================
  // CATEGORY ICON
  // ============================================================

  IconData _getExpenseIcon(String category) {
    switch (category) {
      case 'Food & Mess':
        return Icons.restaurant_rounded;
      case 'Utilities':
        return Icons.bolt_rounded;
      case 'Maintenance':
        return Icons.handyman_rounded;
      case 'Salary':
        return Icons.badge_rounded;
      case 'Groceries':
        return Icons.shopping_cart_rounded;
      case 'Cleaning':
        return Icons.cleaning_services_rounded;
      default:
        return Icons.receipt_long_rounded;
    }
  }

  // ============================================================
  // CONVERT API RESPONSE TO EXPENSE MODEL
  // ============================================================

  Expense _expenseFromJson(Map<String, dynamic> json) {
    final category = _getDisplayCategory(
      json['category']?.toString() ?? 'other',
    );

    final rawDate =
        json['expense_date'] ??
        json['date'] ??
        DateTime.now().toIso8601String();

    final parsedDate = DateTime.tryParse(rawDate.toString()) ?? DateTime.now();

    final rawId = json['expense_id'] ?? json['id'];

    return Expense(
      expenseId: int.tryParse(rawId?.toString() ?? ''),
      title: json['title']?.toString() ?? '',
      category: category,
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0,
      date: parsedDate,
      icon: _getExpenseIcon(category),
      // The current MySQL expenses table has no payment-status column.
      isPaid: true,
      notes: json['description']?.toString() ?? '',
    );
  }

  List<Expense> get _monthExpenses {
    return _expenses.where((expense) {
      return expense.date.year == _selectedMonth.year &&
          expense.date.month == _selectedMonth.month;
    }).toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  List<Expense> get _filteredExpenses {
    if (_selectedCategory == 'All') {
      return _monthExpenses.take(5).toList();
    }

    return _monthExpenses
        .where((expense) => expense.category == _selectedCategory)
        .take(5)
        .toList();
  }

  double get _totalExpenses {
    return _monthExpenses.fold(0, (sum, expense) => sum + expense.amount);
  }

  // ============================================================
  // FORMAT CURRENCY
  // ============================================================

  String _formatCurrency(double amount) {
    final roundedAmount = amount.round();
    final digits = roundedAmount.toString();

    if (digits.length <= 3) return '₹$digits';

    final lastThree = digits.substring(digits.length - 3);
    final remaining = digits.substring(0, digits.length - 3);

    final formattedRemaining = remaining.replaceAllMapped(
      RegExp(r'\B(?=(\d{2})+(?!\d))'),
      (match) => ',',
    );

    return '₹$formattedRemaining,$lastThree';
  }

  // ============================================================
  // FORMAT DATE
  // ============================================================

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

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // ============================================================
  // MONTH NAME
  // ============================================================

  String _monthName(DateTime date) {
    const months = [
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

    return '${months[date.month - 1]} ${date.year}';
  }

  // ============================================================
  // CHANGE MONTH
  // ============================================================

  void _changeMonth(int offset) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + offset,
      );
    });
  }

  // ============================================================
  // PICK MONTH
  // ============================================================

  Future<void> _pickMonth() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'SELECT A DATE IN THE REQUIRED MONTH',
    );

    if (pickedDate != null && mounted) {
      setState(() {
        _selectedMonth = DateTime(pickedDate.year, pickedDate.month);
      });
    }
  }

  // ============================================================
  // OPEN ADD EXPENSE SCREEN
  // ============================================================

  Future<void> _openAddExpenseScreen() async {
    final result = await Navigator.push<AddExpenseResult>(
      context,
      MaterialPageRoute(
        builder: (context) => AddExpenseScreen(
          categories: List<String>.from(_categories),
          pgId: widget.pgId,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        for (final category in result.categories) {
          final alreadyExists = _categories.any(
            (item) => item.toLowerCase() == category.toLowerCase(),
          );

          if (!alreadyExists) {
            _categories.add(category);
          }
        }

        _expenses.add(result.expense);

        _selectedMonth = DateTime(
          result.expense.date.year,
          result.expense.date.month,
        );

        _selectedCategory = 'All';
      });

      _showMessage('Expense added successfully.');
    }
  }

  // ============================================================
  // EDIT EXPENSE
  // ============================================================

  Future<void> _openEditExpenseScreen(Expense expense) async {
    final expenseIndex = _expenses.indexOf(expense);

    final result = await Navigator.push<AddExpenseResult>(
      context,
      MaterialPageRoute(
        builder: (context) => AddExpenseScreen(
          categories: List<String>.from(_categories),
          pgId: widget.pgId,
          initialExpense: expense,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        for (final category in result.categories) {
          final alreadyExists = _categories.any(
            (item) => item.toLowerCase() == category.toLowerCase(),
          );

          if (!alreadyExists) {
            _categories.add(category);
          }
        }

        if (expenseIndex >= 0 && expenseIndex < _expenses.length) {
          _expenses[expenseIndex] = result.expense;
        } else {
          final existingIndex = _expenses.indexWhere(
            (item) => item.expenseId == expense.expenseId,
          );

          if (existingIndex >= 0) {
            _expenses[existingIndex] = result.expense;
          }
        }

        _selectedMonth = DateTime(
          result.expense.date.year,
          result.expense.date.month,
        );

        _selectedCategory = 'All';
      });

      _showMessage('Expense updated successfully.');
    }
  }

  // ============================================================
  // DELETE EXPENSE
  // ============================================================

  Future<void> _deleteExpense(Expense expense) async {
    if (expense.expenseId == null) {
      _showMessage('Unable to delete: Invalid expense ID.');
      return;
    }

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Delete Expense'),
          content: Text('Are you sure you want to delete "${expense.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !mounted) return;

    try {
      final response = await ApiService.deleteExpense(
        pgId: widget.pgId,
        expenseId: expense.expenseId!,
      );

      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'Unable to delete expense.');
      }

      if (!mounted) return;

      setState(() {
        _expenses.removeWhere((item) => item.expenseId == expense.expenseId);
      });

      _showMessage('Expense deleted successfully.');
    } catch (e) {
      _showMessage('Failed to delete expense: $e');
    }
  }

  // ============================================================
  // OPEN ALL EXPENSES SCREEN
  // ============================================================

  Future<void> _openAllExpensesScreen() async {
    final result = await Navigator.push<AllExpensesResult>(
      context,
      MaterialPageRoute(
        builder: (context) => AllExpensesScreen(
          pgId: widget.pgId,
          expenses: List<Expense>.from(_expenses),
          categories: List<String>.from(_categories),
        ),
      ),
    );

    // THE ALL EXPENSES SCREEN RETURNS THE UPDATED LIST WHEN AN EXPENSE IS EDITED.
    if (result != null && mounted) {
      setState(() {
        for (final category in result.categories) {
          final alreadyExists = _categories.any(
            (item) => item.toLowerCase() == category.toLowerCase(),
          );

          if (!alreadyExists) {
            _categories.add(category);
          }
        }

        _expenses
          ..clear()
          ..addAll(result.expenses);
      });
    }
  }

  // ============================================================
  // FILTER DIALOG
  // ============================================================

  void _showFilterDialog() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Filter Expenses',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Choose a category to view its expenses.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 9,
                  runSpacing: 10,
                  children: ['All', ..._categories].map((category) {
                    final isSelected = _selectedCategory == category;

                    return ChoiceChip(
                      label: Text(category),
                      selected: isSelected,
                      onSelected: (_) {
                        setState(() {
                          _selectedCategory = category;
                        });

                        Navigator.pop(context);
                      },
                      selectedColor: const Color(0xFFEFF6FF),
                      backgroundColor: AppColors.background,
                      labelStyle: TextStyle(
                        color: isSelected
                            ? AppColors.primaryBlue
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.primaryBlue
                            : AppColors.border,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() => _selectedCategory = 'All');
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryBlue,
                      side: const BorderSide(color: AppColors.primaryBlue),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Clear Filter'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // MESSAGE
  // ============================================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.darkBlue,
        ),
      );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.darkBlue,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,

        // ========================================================
        // ADD EXPENSE BUTTON
        // ========================================================
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openAddExpenseScreen,
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: AppColors.surface,
          elevation: 4,
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Add Expense',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),

        body: SafeArea(
          top: false,
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.primaryBlue,
                  onRefresh: _loadExpenses,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 20, 18, 100),
                    children: [
                      _buildMonthSelector(),
                      const SizedBox(height: 28),
                      _buildExpenseListHeader(),
                      const SizedBox(height: 14),
                      if (_isLoading && _expenses.isEmpty)
                        const SizedBox(
                          height: 180,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryBlue,
                            ),
                          ),
                        )
                      else if (_filteredExpenses.isEmpty)
                        _buildEmptyState()
                      else
                        ..._filteredExpenses.map(_buildExpenseCard),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,

      // Increased top padding to preserve the existing layout.
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 24),

      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.darkBlue, AppColors.primaryBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(26)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Material(
                color: AppColors.surface.withOpacity(0.14),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: () => Navigator.maybePop(context),
                  borderRadius: BorderRadius.circular(12),
                  child: const SizedBox(
                    height: 42,
                    width: 42,
                    child: Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.surface,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Expenses',
                      style: TextStyle(
                        color: AppColors.surface,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Track and manage your PG expenses',
                      style: TextStyle(color: AppColors.surface, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Material(
                color: AppColors.surface.withOpacity(0.14),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: _showFilterDialog,
                  borderRadius: BorderRadius.circular(12),
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(Icons.tune_rounded, color: AppColors.surface),
                  ),
                ),
              ),
            ],
          ),

          // ========================================================
          // SPACE BETWEEN HEADER TEXT AND TOTAL EXPENSES ROW
          // ========================================================
          const SizedBox(height: 30),

          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: AppColors.surface.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.surface.withOpacity(0.18)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_rounded,
                    color: AppColors.surface,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Expenses',
                        style: TextStyle(
                          color: AppColors.surface,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _formatCurrency(_totalExpenses),
                        style: const TextStyle(
                          color: AppColors.surface,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.trending_up_rounded,
                  color: AppColors.surface,
                  size: 25,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MONTH SELECTOR
  // ============================================================

  Widget _buildMonthSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              color: AppColors.primaryBlue,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: InkWell(
              onTap: _pickMonth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _monthName(_selectedMonth),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Selected month',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: () => _changeMonth(-1),
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.chevron_left_rounded,
              color: AppColors.textSecondary,
            ),
          ),
          IconButton(
            onPressed: () => _changeMonth(1),
            visualDensity: VisualDensity.compact,
            icon: const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // EXPENSE LIST HEADER
  // ============================================================

  Widget _buildExpenseListHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Recent Expenses',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        if (_selectedCategory != 'All')
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _selectedCategory,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.primaryBlue,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        TextButton(
          onPressed: _openAllExpensesScreen,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primaryBlue,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            minimumSize: const Size(0, 36),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            'View All',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // EXPENSE CARD
  // ============================================================

  Widget _buildExpenseCard(Expense expense) {
    const double trailingWidth = 92;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openEditExpenseScreen(expense),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    expense.icon,
                    color: AppColors.primaryBlue,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              expense.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: trailingWidth,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryBlue.withOpacity(
                                      0.10,
                                    ),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: IconButton(
                                    onPressed: () =>
                                        _openEditExpenseScreen(expense),
                                    tooltip: 'Edit expense',
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      color: AppColors.primaryBlue,
                                      size: 17,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.10),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: IconButton(
                                    onPressed: () => _deleteExpense(expense),
                                    tooltip: 'Delete expense',
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: Colors.red,
                                      size: 17,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  expense.category,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_rounded,
                                      color: AppColors.textSecondary,
                                      size: 12,
                                    ),
                                    const SizedBox(width: 5),
                                    Flexible(
                                      child: Text(
                                        _formatDate(expense.date),
                                        style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: trailingWidth,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  _formatCurrency(expense.amount),
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: expense.isPaid
                                        ? const Color(0xFFEFF6FF)
                                        : AppColors.background,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    expense.isPaid ? 'Paid' : 'Pending',
                                    style: TextStyle(
                                      color: expense.isPaid
                                          ? AppColors.primaryBlue
                                          : AppColors.textSecondary,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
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
        ),
      ),
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 38),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              size: 36,
              color: AppColors.primaryBlue,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No expenses found',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Try selecting another month or category, '
            'or add a new expense.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
