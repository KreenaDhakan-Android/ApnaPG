import 'package:flutter/material.dart';
import 'package:apna_pg/core/constants/app_colors.dart';

class AddExpenseScreen extends StatefulWidget {
  final List<String> categories;

  const AddExpenseScreen({super.key, required this.categories});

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

  @override
  void initState() {
    super.initState();

    _categories = List<String>.from(widget.categories);

    if (_categories.isNotEmpty) {
      _newCategory = _categories.first;
    }
  }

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
      prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
      ),
    );
  }

  // ============================================================
  // FIELD LABEL
  // ============================================================

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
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
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textPrimary,
          ),
        ),
        title: const Text(
          'Add New Expense',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Add New Expense',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Enter the details of your PG expense.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),

              const SizedBox(height: 22),

              // ==================================================
              // EXPENSE NAME
              // ==================================================
              _fieldLabel('Expense Name'),

              TextField(
                controller: _titleController,
                textCapitalization: TextCapitalization.words,
                decoration: _inputDecoration(
                  hint: 'e.g. Electricity Bill',
                  icon: Icons.receipt_long_rounded,
                ),
              ),

              const SizedBox(height: 16),

              // ==================================================
              // AMOUNT
              // ==================================================
              _fieldLabel('Amount (₹)'),

              TextField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: _inputDecoration(
                  hint: 'Enter amount',
                  icon: Icons.currency_rupee_rounded,
                ),
              ),

              const SizedBox(height: 16),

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
                      decoration: _inputDecoration(
                        hint: 'Select category',
                        icon: Icons.category_rounded,
                      ),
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
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: () {
                        _newCategoryController.clear();

                        showDialog<void>(
                          context: context,
                          builder: (dialogContext) {
                            return AlertDialog(
                              backgroundColor: AppColors.surface,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                              title: const Text(
                                'Create Category',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              content: TextField(
                                controller: _newCategoryController,
                                textCapitalization: TextCapitalization.words,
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
                                    ),
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    _createNewCategory(dialogContext);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryBlue,
                                    foregroundColor: AppColors.surface,
                                  ),
                                  child: const Text('Create'),
                                ),
                              ],
                            );
                          },
                        );
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: const SizedBox(
                        width: 52,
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

              const SizedBox(height: 16),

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
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_rounded,
                        color: AppColors.primaryBlue,
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Text(
                          _formatDate(_newExpenseDate),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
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

              const SizedBox(height: 16),

              // ==================================================
              // NOTES
              // ==================================================
              _fieldLabel('Notes (Optional)'),

              TextField(
                controller: _notesController,
                maxLines: 2,
                decoration: _inputDecoration(
                  hint: 'Add a short description',
                  icon: Icons.notes_rounded,
                ),
              ),

              const SizedBox(height: 12),

              // ==================================================
              // PAYMENT STATUS
              // ==================================================
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Payment completed',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text(
                  'Turn off if the expense is still pending.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                value: _newExpensePaid,
                activeThumbColor: AppColors.primaryBlue,
                onChanged: (value) {
                  setState(() {
                    _newExpensePaid = value;
                  });
                },
              ),

              const SizedBox(height: 18),

              // ==================================================
              // SAVE EXPENSE
              // ==================================================
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveExpense,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Save Expense'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: AppColors.surface,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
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
  // SAVE EXPENSE
  // ============================================================

  void _saveExpense() {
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

    final expense = Expense(
      title: title,
      category: _newCategory,
      amount: amount,
      date: _newExpenseDate,
      icon: _categoryIcon(_newCategory),
      isPaid: _newExpensePaid,
      notes: _notesController.text.trim(),
    );

    Navigator.pop(
      context,
      AddExpenseResult(
        expense: expense,
        categories: List<String>.from(_categories),
      ),
    );
  }
}

// ================================================================
// EXPENSE MODEL
// ================================================================

class Expense {
  final String title;
  final String category;
  final double amount;
  final DateTime date;
  final IconData icon;
  final bool isPaid;
  final String notes;

  const Expense({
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

  const AddExpenseResult({required this.expense, required this.categories});
}
