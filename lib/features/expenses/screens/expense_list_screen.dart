import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../models/expense_model.dart';
import '../providers/expense_provider.dart';
import 'add_edit_expense_screen.dart';
import 'expense_detail_screen.dart';

class ExpenseListScreen extends ConsumerStatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  ConsumerState<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends ConsumerState<ExpenseListScreen> {
  @override
  Widget build(BuildContext context) {
    final expenses = ref.watch(filteredExpensesProvider);
    final filter = ref.watch(expenseFilterProvider);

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
        title: const Text('Expenses',
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.navy)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Filter bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Row(
              children: [
                _filterChip(
                  icon: Icons.calendar_month_rounded,
                  label: _dateLabel(filter),
                  onTap: () => _pickDateRange(context),
                ),
                const SizedBox(width: 8),
                _filterChip(
                  icon: Icons.category_rounded,
                  label: filter.category?.label ?? 'All Categories',
                  onTap: () => _pickCategory(context),
                ),
                if (filter.category != null || filter.from != null) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => ref
                        .read(expenseFilterProvider.notifier)
                        .clear(),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.close_rounded,
                          color: AppColors.error, size: 18),
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Summary header
          if (expenses.isNotEmpty)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_wallet_rounded,
                        color: AppColors.error, size: 20),
                    const SizedBox(width: 10),
                    const Text('Total Expenses',
                        style: TextStyle(
                            fontSize: 13, color: AppColors.textMedium)),
                    const Spacer(),
                    Text(
                      '₹${NumberFormat('#,##,##0').format(totalExpensesPaise(expenses) / 100)}',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.error),
                    ),
                  ],
                ),
              ),
            ),
          // List
          Expanded(
            child: expenses.isEmpty
                ? _emptyState(context)
                : _groupedList(expenses),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AddEditExpenseScreen(),
          ),
        ),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  Widget _groupedList(List<ExpenseModel> expenses) {
    // Group by date
    final Map<String, List<ExpenseModel>> grouped = {};
    for (final e in expenses) {
      final key = DateFormat('dd MMM yyyy').format(e.date);
      grouped.putIfAbsent(key, () => []).add(e);
    }
    final keys = grouped.keys.toList();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
      itemCount: keys.length,
      itemBuilder: (context, i) {
        final dateKey = keys[i];
        final items = grouped[dateKey]!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8, top: 4),
              child: Text(dateKey,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMedium)),
            ),
            ...items.map((e) => _expenseTile(context, e)),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }

  Widget _expenseTile(BuildContext context, ExpenseModel e) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ExpenseDetailScreen(expenseId: e.id),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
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
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(e.category.emoji,
                  style: const TextStyle(fontSize: 18)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.title,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark)),
                  const SizedBox(height: 2),
                  Text(
                    '${e.category.label} · ${e.paymentMethod.label}',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textMedium),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${NumberFormat('#,##,##0').format(e.amountRupees)}',
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.error),
                ),
                const Icon(Icons.chevron_right_rounded,
                    color: AppColors.textLight, size: 18),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.search_off_rounded,
                color: AppColors.primary, size: 42),
          ),
          const SizedBox(height: 16),
          const Text('No Expenses Yet',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy)),
          const SizedBox(height: 6),
          const Text(
            'Start adding your business expenses\nto track and generate reports.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.textMedium),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AddEditExpenseScreen(),
              ),
            ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('+ Add Expense'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                  horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFDDE1E8)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: AppColors.primary),
            const SizedBox(width: 5),
            Text(label,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textDark)),
            const SizedBox(width: 3),
            const Icon(Icons.keyboard_arrow_down_rounded,
                size: 15, color: AppColors.textMedium),
          ],
        ),
      ),
    );
  }

  String _dateLabel(ExpenseFilter filter) {
    if (filter.from == null && filter.to == null) return 'This Month';
    if (filter.from != null && filter.to != null) {
      return '${DateFormat('dd MMM').format(filter.from!)} - ${DateFormat('dd MMM').format(filter.to!)}';
    }
    return 'Custom';
  }

  Future<void> _pickDateRange(BuildContext context) async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme:
              const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (range != null) {
      ref
          .read(expenseFilterProvider.notifier)
          .setDateRange(range.start, range.end);
    }
  }

  Future<void> _pickCategory(BuildContext context) async {
    final current = ref.read(expenseFilterProvider).category;
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _CategorySheet(
        selected: current,
        onPick: (cat) {
          ref
              .read(expenseFilterProvider.notifier)
              .setCategory(cat);
          Navigator.pop(context);
        },
      ),
    );
  }
}

class _CategorySheet extends StatelessWidget {
  const _CategorySheet({this.selected, required this.onPick});
  final ExpenseCategory? selected;
  final void Function(ExpenseCategory?) onPick;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          const Text('Filter by Category',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy)),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.select_all_rounded,
                color: AppColors.primary),
            title: const Text('All Categories'),
            trailing: selected == null
                ? const Icon(Icons.check_rounded, color: AppColors.primary)
                : null,
            onTap: () => onPick(null),
          ),
          const Divider(height: 1),
          ...ExpenseCategory.values.map((c) => ListTile(
                leading: Text(c.emoji,
                    style: const TextStyle(fontSize: 20)),
                title: Text(c.label),
                trailing: selected == c
                    ? const Icon(Icons.check_rounded,
                        color: AppColors.primary)
                    : null,
                onTap: () => onPick(c),
              )),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
