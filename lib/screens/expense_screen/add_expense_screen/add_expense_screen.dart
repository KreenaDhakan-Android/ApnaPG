
import 'package:flutter/material.dart';
import 'package:apna_pg/core/constants/app_colors.dart';
import 'package:apna_pg/core/network/api_service.dart';

class AddExpenseScreen extends StatefulWidget {
  final List<String> categories;

  // THE SELECTED PG ID.
  final int pgId;

  // WHEN AN EXPENSE IS GIVEN, THE SCREEN OPENS IN EDIT MODE WITH ITS DETAILS.
  final Expense? initialExpense;

  const AddExpenseScreen({
    super.key,
    required this.categories,
    required this.pgId,
    this.initialExpense,
  });

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  // ============================================================
  // CONTROLLERS
  // ============================================================

  final TextEditingController _titleController = TextEditingController();

  final TextEditingController _amountController = TextEditingController();

  final TextEditingController _notesController = TextEditingController();

  final TextEditingController _newCategoryController = TextEditingController();

  // ============================================================
  // VARIABLES
  // ============================================================

  late List<String> _categories;

  String _newCategory = '';

  DateTime _newExpenseDate = DateTime.now();

  bool _newExpensePaid = true;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    _categories = List<String>.from(widget.categories);

    if (_categories.isNotEmpty) {
      _newCategory = _categories.first;
    }

    // EDIT MODE: FILL THE FORM WITH THE EXPENSE THAT IS BEING EDITED.
    final expense = widget.initialExpense;

    if (expense != null) {
      _titleController.text = expense.title;

      _amountController.text = expense.amount == expense.amount.roundToDouble()
          ? expense.amount.toInt().toString()
          : expense.amount.toString();

      _notesController.text = expense.notes;

      if (!_categories.any((item) => item == expense.category)) {
        _categories.add(expense.category);
      }

      _newCategory = expense.category;

      _newExpenseDate = expense.date;

      _newExpensePaid = expense.isPaid;
    }
  }

  bool get _isEditing => widget.initialExpense != null;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    _newCategoryController.dispose();

    super.dispose();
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
  // DATABASE CATEGORY MAPPING
  // ============================================================

  String _getDatabaseCategory(String category) {
    switch (category) {
      case 'Food & Mess':
      case 'Groceries':
        return 'food';

      case 'Utilities':
        return 'electricity';

      case 'Maintenance':
        return 'maintenance';

      case 'Salary':
        return 'salary';

      case 'Cleaning':
        return 'housekeeping';

      default:
        return 'other';
    }
  }

  // ============================================================
  // CATEGORY ICON
  // ============================================================

  IconData _categoryIcon(String category) {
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
  // INPUT DECORATION
  // ============================================================

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.primaryBlue, size: 21),
      filled: true,
      fillColor: const Color(0xFFF3FAFF),
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
      hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
      ),
    );
  }

  // ============================================================
  // FIELD LABEL
  // ============================================================

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ],
      ),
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
  // CREATE NEW CATEGORY
  // ============================================================

  void _createNewCategory(BuildContext dialogContext) {
    final category = _newCategoryController.text.trim();

    if (category.isEmpty) {
      _showMessage('Please enter a category name.');
      return;
    }

    final alreadyExists = _categories.any(
          (item) => item.toLowerCase() == category.toLowerCase(),
    );

    if (alreadyExists) {
      _showMessage('This category already exists.');
      return;
    }

    setState(() {
      _categories.add(category);
      _newCategory = category;
    });

    _newCategoryController.clear();

    Navigator.pop(dialogContext);

    _showMessage('Category created successfully.');
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.textWhite,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 72,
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
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textWhite,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEditing ? 'Edit Expense' : 'Add New Expense',
              style: const TextStyle(
                color: AppColors.textWhite,
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              _isEditing
                  ? 'Update the details of this expense.'
                  : 'Enter the details of your PG expense.',
              style: const TextStyle(
                color: AppColors.textWhite,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ==================================================
                    // CARD HEADER
                    // ==================================================
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.primaryBlue.withOpacity(0.18),
                                AppColors.primaryBlue.withOpacity(0.06),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.receipt_long_rounded,
                            color: AppColors.primaryBlue,
                            size: 25,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Expense Information',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    const Divider(height: 1, color: AppColors.border),

                    const SizedBox(height: 22),

                    // ==================================================
                    // EXPENSE NAME
                    // ==================================================
                    _fieldLabel('Expense Name'),

                    TextField(
                      controller: _titleController,
                      textCapitalization: TextCapitalization.words,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                      decoration: _inputDecoration(
                        hint: 'e.g. Electricity Bill',
                        icon: Icons.receipt_long_rounded,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ==================================================
                    // AMOUNT
                    // ==================================================
                    _fieldLabel('Amount (₹)'),

                    TextField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                      decoration: _inputDecoration(
                        hint: 'Enter amount',
                        icon: Icons.currency_rupee_rounded,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ==================================================
                    // CATEGORY
                    // ==================================================
                    _fieldLabel('Category'),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _newCategory.isNotEmpty ? _newCategory : null,
                            isExpanded: true,
                            menuMaxHeight: 300,
                            borderRadius: BorderRadius.circular(16),
                            icon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.textSecondary,
                            ),
                            decoration: _inputDecoration(
                              hint: 'Select category',
                              icon: Icons.category_rounded,
                            ),
                            selectedItemBuilder: (context) {
                              return _categories.map((category) {
                                return Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    category,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                );
                              }).toList();
                            },
                            items: _categories.map((category) {
                              return DropdownMenuItem<String>(
                                value: category,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 8,
                                  ),
                                  child: Text(
                                    category,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _newCategory = value;
                                });
                              }
                            },
                          ),
                        ),

                        const SizedBox(width: 10),

                        Material(
                          color: AppColors.primaryBlue.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            onTap: () {
                              _newCategoryController.clear();

                              showDialog<void>(
                                context: context,
                                builder: (dialogContext) {
                                  return AlertDialog(
                                    backgroundColor: AppColors.surface,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(22),
                                    ),
                                    title: Row(
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryBlue
                                                .withOpacity(0.10),
                                            borderRadius:
                                            BorderRadius.circular(12),
                                          ),
                                          child: const Icon(
                                            Icons.category_rounded,
                                            color: AppColors.primaryBlue,
                                            size: 22,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        const Expanded(
                                          child: Text(
                                            'Create Category',
                                            style: TextStyle(
                                              color: AppColors.textPrimary,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 17,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    content: TextField(
                                      controller: _newCategoryController,
                                      textCapitalization:
                                      TextCapitalization.words,
                                      autofocus: true,
                                      decoration: _inputDecoration(
                                        hint: 'Enter category name',
                                        icon: Icons.category_outlined,
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(dialogContext);
                                        },
                                        child: const Text(
                                          'Cancel',
                                          style: TextStyle(
                                            color: AppColors.textSecondary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          _createNewCategory(dialogContext);
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                          AppColors.primaryBlue,
                                          foregroundColor: AppColors.surface,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.circular(12),
                                          ),
                                        ),
                                        child: const Text(
                                          'Create',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: const SizedBox(
                              width: 54,
                              height: 56,
                              child: Icon(
                                Icons.add_rounded,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ==================================================
                    // EXPENSE DATE
                    // ==================================================
                    _fieldLabel('Expense Date'),

                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _newExpenseDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );

                        if (picked != null && mounted) {
                          setState(() {
                            _newExpenseDate = picked;
                          });
                        }
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3FAFF),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_month_rounded,
                              color: AppColors.primaryBlue,
                              size: 21,
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Text(
                                _formatDate(_newExpenseDate),
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),

                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ==================================================
                    // NOTES
                    // ==================================================
                    _fieldLabel('Notes (Optional)'),

                    TextField(
                      controller: _notesController,
                      maxLines: 2,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                      decoration: _inputDecoration(
                        hint: 'Add a short description',
                        icon: Icons.notes_rounded,
                      ),
                    ),

                    const SizedBox(height: 22),

                    // ==================================================
                    // PAYMENT STATUS
                    // ==================================================
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: _newExpensePaid
                            ? AppColors.primaryBlue.withOpacity(0.06)
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _newExpensePaid
                              ? AppColors.primaryBlue.withOpacity(0.30)
                              : AppColors.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.primaryBlue.withOpacity(0.10),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _newExpensePaid
                                  ? Icons.check_circle_rounded
                                  : Icons.schedule_rounded,
                              color: AppColors.primaryBlue,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Payment completed',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Turn off if the expense is still pending.',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _newExpensePaid,
                            activeThumbColor: AppColors.primaryBlue,
                            onChanged: (value) {
                              setState(() {
                                _newExpensePaid = value;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              // ==================================================
              // SAVE EXPENSE
              // ==================================================
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryBlue.withOpacity(0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: SizedBox(
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: _isSaving ? null : _saveExpense,
                    icon: Icon(
                      _isEditing ? Icons.check_rounded : Icons.add_rounded,
                      size: 22,
                    ),
                    label: Text(
                      _isSaving
                          ? 'Please wait...'
                          : _isEditing
                          ? 'Update Expense'
                          : 'Save Expense',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: AppColors.surface,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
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
  // SAVE / UPDATE EXPENSE
  // ============================================================

  Future<void> _saveExpense() async {
    if (_isSaving) return;

    final title = _titleController.text.trim();

    final amount = double.tryParse(_amountController.text.trim());

    if (title.isEmpty) {
      _showMessage('Please enter an expense name.');
      return;
    }

    if (amount == null || amount <= 0) {
      _showMessage('Please enter a valid amount.');
      return;
    }

    if (_newCategory.isEmpty) {
      _showMessage('Please select a category.');
      return;
    }

    if (widget.pgId <= 0) {
      _showMessage('Please select a valid PG.');
      return;
    }

    final expenseDate =
        '${_newExpenseDate.year}-'
        '${_newExpenseDate.month.toString().padLeft(2, '0')}-'
        '${_newExpenseDate.day.toString().padLeft(2, '0')}';

    final databaseCategory = _getDatabaseCategory(_newCategory);

    final description = _notesController.text.trim();

    setState(() {
      _isSaving = true;
    });

    try {
      Map<String, dynamic> response;

      int? savedExpenseId = widget.initialExpense?.expenseId;

      if (_isEditing) {
        if (savedExpenseId == null) {
          _showMessage(
            'Expense ID is missing. Cannot update this expense.',
          );
          return;
        }

        response = await ApiService.updateExpense(
          pgId: widget.pgId,
          expenseId: savedExpenseId,
          title: title,
          category: databaseCategory,
          amount: amount,
          paymentMethod: 'cash',
          expenseDate: expenseDate,
          description: description,
        );
      } else {
        response = await ApiService.addExpense(
          pgId: widget.pgId,
          title: title,
          category: databaseCategory,
          amount: amount,
          paymentMethod: 'cash',
          expenseDate: expenseDate,
          description: description,
        );

        final responseData = response['data'];

        savedExpenseId = response['expense_id'] is int
            ? response['expense_id'] as int
            : responseData is Map
            ? int.tryParse(
          responseData['expense_id']?.toString() ?? '',
        )
            : int.tryParse(
          response['expense_id']?.toString() ?? '',
        );
      }

      if (!mounted) return;

      final expense = Expense(
        expenseId: savedExpenseId,
        title: title,
        category: _newCategory,
        amount: amount,
        date: _newExpenseDate,
        icon: _categoryIcon(_newCategory),
        isPaid: _newExpensePaid,
        notes: description,
      );

      Navigator.pop(
        context,
        AddExpenseResult(
          expense: expense,
          categories: List<String>.from(_categories),
        ),
      );
    } catch (e) {
      _showMessage(
        'Failed to ${_isEditing ? 'update' : 'save'} expense: $e',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
}

// ================================================================
// EXPENSE MODEL
// ================================================================

class Expense {
  final int? expenseId;
  final String title;
  final String category;
  final double amount;
  final DateTime date;
  final IconData icon;
  final bool isPaid;
  final String notes;

  const Expense({
    this.expenseId,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    required this.icon,
    required this.isPaid,
    this.notes = '',
  });
}

// ================================================================
// ADD EXPENSE RESULT
// ================================================================

class AddExpenseResult {
  final Expense expense;
  final List<String> categories;

  const AddExpenseResult({
    required this.expense,
    required this.categories,
  });
}
