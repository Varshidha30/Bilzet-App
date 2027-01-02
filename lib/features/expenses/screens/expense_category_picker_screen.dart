import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../models/expense_model.dart';

class ExpenseCategoryPickerScreen extends StatefulWidget {
  const ExpenseCategoryPickerScreen({
    super.key,
    this.selected,
  });

  final ExpenseCategory? selected;

  @override
  State<ExpenseCategoryPickerScreen> createState() =>
      _ExpenseCategoryPickerScreenState();
}

class _ExpenseCategoryPickerScreenState
    extends State<ExpenseCategoryPickerScreen> {
  String _query = '';
  ExpenseCategory? _picked;

  @override
  void initState() {
    super.initState();
    _picked = widget.selected;
  }

  @override
  Widget build(BuildContext context) {
    final cats = ExpenseCategory.values
        .where((c) =>
            _query.isEmpty ||
            c.label.toLowerCase().contains(_query.toLowerCase()))
        .toList();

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
        title: const Text(
          'Expense Category',
          style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.navy),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search category...',
                hintStyle:
                    const TextStyle(fontSize: 14, color: AppColors.textLight),
                prefixIcon: const Icon(Icons.search_rounded,
                    color: AppColors.textMedium, size: 20),
                filled: true,
                fillColor: AppColors.background,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          // Category list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              itemCount: cats.length,
              itemBuilder: (context, index) {
                final cat = cats[index];
                final isSelected = cat == _picked;
                return GestureDetector(
                  onTap: () {
                    setState(() => _picked = cat);
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                            color: AppColors.shadowColor,
                            blurRadius: 6,
                            offset: Offset(0, 2)),
                      ],
                    ),
                    child: Row(
                      children: [
                        Text(cat.emoji,
                            style: const TextStyle(fontSize: 22)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            cat.label,
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textDark),
                          ),
                        ),
                        if (isSelected)
                          const Icon(Icons.radio_button_checked_rounded,
                              color: AppColors.primary, size: 22)
                        else
                          const Icon(Icons.radio_button_unchecked_rounded,
                              color: AppColors.textLight, size: 22),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ElevatedButton(
            onPressed: _picked == null
                ? null
                : () => Navigator.pop(context, _picked),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.4),
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text(
              'Select Category',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
