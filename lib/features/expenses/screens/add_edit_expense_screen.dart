import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../models/expense_model.dart';
import '../providers/expense_provider.dart';
import 'expense_category_picker_screen.dart';

class AddEditExpenseScreen extends ConsumerStatefulWidget {
  const AddEditExpenseScreen({super.key, this.existing});

  /// Pass an existing expense to enter edit mode.
  final ExpenseModel? existing;

  @override
  ConsumerState<AddEditExpenseScreen> createState() =>
      _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends ConsumerState<AddEditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  ExpenseCategory? _category;
  DateTime _date = DateTime.now();
  ExpensePaymentMethod _paymentMethod = ExpensePaymentMethod.cash;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final e = widget.existing!;
      _titleCtrl.text = e.title;
      _amountCtrl.text = (e.amountPaise / 100).toStringAsFixed(2);
      _notesCtrl.text = e.notes;
      _category = e.category;
      _date = e.date;
      _paymentMethod = e.paymentMethod;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickCategory() async {
    final picked = await Navigator.push<ExpenseCategory>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ExpenseCategoryPickerScreen(selected: _category),
      ),
    );
    if (picked != null) setState(() => _category = picked);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_category == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }
    setState(() => _saving = true);

    final amountPaise =
        (double.parse(_amountCtrl.text.trim()) * 100).round();

    if (_isEditing) {
      ref.read(expenseProvider.notifier).updateExpense(
            widget.existing!.copyWith(
              title: _titleCtrl.text.trim(),
              category: _category,
              amountPaise: amountPaise,
              date: _date,
              paymentMethod: _paymentMethod,
              notes: _notesCtrl.text.trim(),
            ),
          );
    } else {
      ref.read(expenseProvider.notifier).addExpense(
            ExpenseModel(
              id: '',
              title: _titleCtrl.text.trim(),
              category: _category!,
              amountPaise: amountPaise,
              date: _date,
              paymentMethod: _paymentMethod,
              notes: _notesCtrl.text.trim(),
            ),
          );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.navy, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEditing ? 'Edit Expense' : 'Add Expense',
          style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.navy),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label('Expense Title *'),
              const SizedBox(height: 6),
              _textField(
                controller: _titleCtrl,
                hint: 'Enter expense name',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              _label('Category *'),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: _pickCategory,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  child: Row(
                    children: [
                      if (_category != null) ...[
                        Text(_category!.emoji,
                            style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 10),
                        Text(_category!.label,
                            style: const TextStyle(
                                fontSize: 14, color: AppColors.textDark)),
                      ] else
                        const Text('Select category',
                            style: TextStyle(
                                fontSize: 14, color: AppColors.textLight)),
                      const Spacer(),
                      const Icon(Icons.keyboard_arrow_down_rounded,
                          color: AppColors.textMedium),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _label('Amount (₹) *'),
              const SizedBox(height: 6),
              _textField(
                controller: _amountCtrl,
                hint: '0.00',
                prefix: const Padding(
                  padding: EdgeInsets.only(left: 14, right: 4),
                  child: Text('₹',
                      style: TextStyle(
                          fontSize: 16, color: AppColors.textMedium)),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                      RegExp(r'^\d+\.?\d{0,2}')),
                ],
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  final d = double.tryParse(v.trim());
                  if (d == null || d <= 0) {
                    return 'Please enter a valid amount greater than 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _label('Date *'),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  child: Row(
                    children: [
                      Text(
                        DateFormat('dd MMM yyyy').format(_date),
                        style: const TextStyle(
                            fontSize: 14, color: AppColors.textDark),
                      ),
                      const Spacer(),
                      const Icon(Icons.calendar_month_rounded,
                          color: AppColors.textMedium, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _label('Payment Method *'),
              const SizedBox(height: 8),
              _paymentMethodRow(),
              const SizedBox(height: 16),
              _label('Notes (Optional)'),
              const SizedBox(height: 6),
              _textField(
                controller: _notesCtrl,
                hint: 'Add remarks...',
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ElevatedButton(
            onPressed: _saving ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              _isEditing ? 'Update Expense' : 'Save Expense',
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Text(
        text,
        style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark),
      );

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
    Widget? prefix,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 14, color: AppColors.textDark),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle:
            const TextStyle(fontSize: 14, color: AppColors.textLight),
        prefix: prefix,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
    );
  }

  Widget _paymentMethodRow() {
    return Row(
      children: ExpensePaymentMethod.values.map((m) {
        final selected = m == _paymentMethod;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => setState(() => _paymentMethod = m),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color:
                    selected ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: selected
                        ? AppColors.primary
                        : const Color(0xFFDDE1E8)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    m == ExpensePaymentMethod.cash
                        ? Icons.payments_rounded
                        : m == ExpensePaymentMethod.upi
                            ? Icons.qr_code_rounded
                            : Icons.account_balance_rounded,
                    size: 16,
                    color: selected ? Colors.white : AppColors.textMedium,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    m.label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : AppColors.textMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
