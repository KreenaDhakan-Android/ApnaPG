import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/network/api_service.dart';
import 'package:apna_pg/screens/expense_screen/add_expense_screen/add_expense_screen.dart';

// ================================================================
// ALL EXPENSES RESULT
// RETURNED TO THE EXPENSE SCREEN WHEN AN EXPENSE WAS EDITED OR DELETED.
// ================================================================

class AllExpensesResult {
  final List<Expense> expenses;
  final List<String> categories;

  const AllExpensesResult({
    required this.expenses,
    required this.categories,
  });
}

class AllExpensesScreen extends StatefulWidget {
  final List<Expense> expenses;
  final List<String> categories;
  final int pgId;

  const AllExpensesScreen({
    super.key,
    required this.expenses,
    required this.categories,
    required this.pgId,
  });

  @override
  State<AllExpensesScreen> createState() => _AllExpensesScreenState();
}

class _AllExpensesScreenState extends State<AllExpensesScreen> {
  late List<Expense> _expenses;
  late List<String> _categories;

  bool _changed = false;

  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();

    _expenses = List<Expense>.from(widget.expenses);
    _categories = List<String>.from(widget.categories);
  }

  // ============================================================
  // SORTED EXPENSES (NEWEST FIRST)
  // ============================================================

  List<Expense> get _sortedExpenses {
    return List<Expense>.from(_expenses)
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  List<Expense> get _filteredExpenses {
    if (_selectedCategory == 'All') {
      return _sortedExpenses;
    }

    return _sortedExpenses
        .where((expense) => expense.category == _selectedCategory)
        .toList();
  }

  double get _totalExpenses {
    return _expenses.fold(0, (sum, expense) => sum + expense.amount);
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
  // EDIT EXPENSE
  // ============================================================

  Future<void> _openEditScreen(Expense expense) async {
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

    if (result == null || !mounted) return;

    final index = _expenses.indexWhere((item) => identical(item, expense));

    setState(() {
      for (final category in result.categories) {
        final alreadyExists = _categories.any(
              (item) => item.toLowerCase() == category.toLowerCase(),
        );

        if (!alreadyExists) {
          _categories.add(category);
        }
      }

      if (index != -1) {
        _expenses[index] = result.expense;
      }

      _changed = true;
    });

    _showMessage('Expense updated successfully.');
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
          content: Text(
            'Are you sure you want to delete "${expense.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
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
        _expenses.removeWhere(
              (item) => item.expenseId == expense.expenseId,
        );
        _changed = true;
      });

      _showMessage('Expense deleted successfully.');
    } catch (e) {
      _showMessage('Failed to delete expense: $e');
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final list = _filteredExpenses;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        // SEND THE UPDATED EXPENSES BACK WHEN SOMETHING WAS EDITED OR DELETED.
        Navigator.pop(
          context,
          _changed
              ? AllExpensesResult(
            expenses: List<Expense>.from(_expenses),
            categories: List<String>.from(_categories),
          )
              : null,
        );
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: AppColors.darkBlue,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            top: false,
            child: Column(
              children: [
                _buildHeader(context),
                _buildCategoryFilter(),
                Expanded(
                  child: list.isEmpty
                      ? ListView(
                    padding: const EdgeInsets.fromLTRB(18, 20, 18, 30),
                    children: [_buildEmptyState()],
                  )
                      : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(18, 20, 18, 30),
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      return _buildExpenseCard(list[index]);
                    },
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
  // HEADER
  // ============================================================

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.darkBlue, AppColors.primaryBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(26),
        ),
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
                      'All Expenses',
                      style: TextStyle(
                        color: AppColors.surface,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Tap an expense to edit it',
                      style: TextStyle(
                        color: AppColors.surface,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: AppColors.surface.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.surface.withOpacity(0.18),
              ),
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
                Text(
                  '${_expenses.length} ${_expenses.length == 1 ? 'expense' : 'expenses'}',
                  style: const TextStyle(
                    color: AppColors.surface,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CATEGORY FILTER (DROPDOWN)
  // ============================================================

  Widget _buildCategoryFilter() {
    final options = [
      'All',
      ..._categories.where((category) => category.toLowerCase() != 'all'),
    ];

    // Keep the selected value valid if the categories change.
    if (!options.contains(_selectedCategory)) {
      _selectedCategory = 'All';
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _selectedCategory,
            isExpanded: true,
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.primaryBlue,
              size: 25,
            ),
            borderRadius: BorderRadius.circular(12),
            dropdownColor: AppColors.surface,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            items: options.map((category) {
              return DropdownMenuItem<String>(
                value: category,
                child: Row(
                  children: [
                    Icon(
                      category == 'All'
                          ? Icons.receipt_long_rounded
                          : Icons.category_rounded,
                      size: 18,
                      color: AppColors.primaryBlue,
                    ),
                    const SizedBox(width: 10),
                    Text(category),
                  ],
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                _selectedCategory = value;
              });
            },
          ),
        ),
      ),
    );
  }

  // ============================================================
  // EXPENSE CARD (TAP TO EDIT)
  // ============================================================

  Widget _buildExpenseCard(Expense expense) {
    const double trailingWidth = 125;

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
          onTap: () => _openEditScreen(expense),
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
                      // EXPENSE NAME AND RIGHT-SIDE EDIT ICON.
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
                                    color: AppColors.primaryBlue.withOpacity(0.10),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: const Icon(
                                    Icons.edit_outlined,
                                    color: AppColors.primaryBlue,
                                    size: 17,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                GestureDetector(
                                  onTap: () => _deleteExpense(expense),
                                  child: Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      color: Colors.red.withOpacity(0.10),
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    child: const Icon(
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

                      // CATEGORY AND DATE ON THE LEFT; AMOUNT AND STATUS BELOW THE EDIT ICON.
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
          Text(
            _expenses.isEmpty ? 'No expenses yet' : 'No expenses found',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            _expenses.isEmpty
                ? 'Expenses you add will appear here.'
                : 'There are no expenses in this category.',
            textAlign: TextAlign.center,
            style: const TextStyle(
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
