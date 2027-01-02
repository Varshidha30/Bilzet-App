import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/custom_card.dart';
import '../../../features/invoices/providers/invoice_provider.dart';
import '../models/expense_model.dart';
import '../providers/expense_provider.dart';
import 'add_edit_expense_screen.dart';
import 'expense_detail_screen.dart';
import '../reports/sales_report_screen.dart';
import '../reports/expense_report_screen.dart';
import '../reports/sales_minus_expenses_screen.dart';

class ExpensesDashboardScreen extends ConsumerStatefulWidget {
  const ExpensesDashboardScreen({super.key});

  @override
  ConsumerState<ExpensesDashboardScreen> createState() =>
      _ExpensesDashboardScreenState();
}

class _ExpensesDashboardScreenState
    extends ConsumerState<ExpensesDashboardScreen> {
  int _tab = 0; // 0=Overview 1=List 2=Reports

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _topBar(),
            _tabBar(),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: const [
                  _OverviewTab(),
                  ExpenseListScreenBody(),
                  _ReportsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _tab == 1
          ? FloatingActionButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddEditExpenseScreen(),
                ),
              ),
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.add_rounded, color: Colors.white),
            )
          : null,
    );
  }

  Widget _topBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('Expenses',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy)),
              Text('Track and manage your business expenses',
                  style: TextStyle(
                      fontSize: 11, color: AppColors.textMedium)),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.notifications_outlined,
                color: AppColors.navy, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _tabBar() {
    const labels = ['Overview', 'List', 'Reports'];
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Row(
        children: List.generate(labels.length, (i) {
          final selected = i == _tab;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _tab = i),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color:
                      selected ? AppColors.primary : AppColors.background,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  labels[i],
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : AppColors.textMedium),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// â”€â”€ Overview tab â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class _OverviewTab extends ConsumerWidget {
  const _OverviewTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenses = ref.watch(expenseProvider);
    final invoices = ref.watch(invoiceProvider);

    // This month
    final now = DateTime.now();
    final monthExpenses = expenses.where((e) =>
        e.date.year == now.year && e.date.month == now.month).toList();
    final totalSalesPaise = invoices
        .where((inv) =>
            inv.date.year == now.year && inv.date.month == now.month)
        .fold<int>(0, (s, inv) => s + inv.grandTotalPaise);
    final totalExpPaise = totalExpensesPaise(monthExpenses);
    final diff = totalSalesPaise - totalExpPaise;

    // Top categories
    final catTotals = categoryTotals(monthExpenses);
    final sortedCats = catTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topCats = sortedCats.take(3).toList();

    // Last 7 days trend (simple)
    final last7 = List.generate(7, (i) {
      final d = now.subtract(Duration(days: 6 - i));
      final total = expenses
          .where((e) =>
              e.date.year == d.year &&
              e.date.month == d.month &&
              e.date.day == d.day)
          .fold<int>(0, (s, e) => s + e.amountPaise);
      return total / 100;
    });

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary cards
          Row(
            children: [
              _summaryCard('Total Sales',
                  'â‚¹${NumberFormat('#,##,##0').format(totalSalesPaise / 100)}',
                  Icons.trending_up_rounded, AppColors.success,
                  const Color(0xFFE8F5E9)),
              const SizedBox(width: 10),
              _summaryCard('Total Expenses',
                  'â‚¹${NumberFormat('#,##,##0').format(totalExpPaise / 100)}',
                  Icons.account_balance_wallet_rounded, AppColors.error,
                  const Color(0xFFFFEBEE)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _summaryCard(
                'Sales - Expenses',
                'â‚¹${NumberFormat('#,##,##0').format(diff.abs() / 100)}',
                Icons.balance_rounded,
                diff >= 0 ? AppColors.primary : AppColors.error,
                diff >= 0
                    ? AppColors.primary.withValues(alpha: 0.08)
                    : const Color(0xFFFFEBEE),
              ),
              const SizedBox(width: 10),
              _summaryCard(
                'This Month',
                DateFormat('MMM yyyy').format(now),
                Icons.calendar_month_rounded,
                AppColors.primary,
                AppColors.primary.withValues(alpha: 0.08),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Trend chart (bar)
          const Text('Expense Trend',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy)),
          const SizedBox(height: 4),
          const Text('Last 7 Days',
              style: TextStyle(fontSize: 11, color: AppColors.textMedium)),
          const SizedBox(height: 10),
          CustomCard(
            padding: const EdgeInsets.all(14),
            child: _BarChart(values: last7),
          ),
          const SizedBox(height: 20),
          // Top categories
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Top Expense Categories',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy)),
            ],
          ),
          const SizedBox(height: 10),
          if (topCats.isEmpty)
            const _EmptyHint(message: 'No expenses this month.')
          else
            ...topCats.map((e) => _categoryBar(e.key, e.value, totalExpPaise)),
        ],
      ),
    );
  }

  Widget _summaryCard(String label, String value, IconData icon,
      Color color, Color bg) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(value,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: color)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textMedium)),
          ],
        ),
      ),
    );
  }

  Widget _categoryBar(
      ExpenseCategory cat, int amountPaise, int totalPaise) {
    final pct = totalPaise > 0 ? amountPaise / totalPaise : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(cat.emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(cat.label,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark)),
                    Text(
                      'â‚¹${NumberFormat('#,##,##0').format(amountPaise / 100)}',
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pct.clamp(0.0, 1.0),
                    minHeight: 6,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// â”€â”€ Simple bar chart â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class _BarChart extends StatelessWidget {
  const _BarChart({required this.values});
  final List<double> values;

  @override
  Widget build(BuildContext context) {
    final max = values.fold(0.0, (m, v) => v > m ? v : m);
    final labels = List.generate(7, (i) {
      final d = DateTime.now().subtract(Duration(days: 6 - i));
      return DateFormat('d').format(d);
    });

    return SizedBox(
      height: 100,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(values.length, (i) {
          final ratio = max > 0 ? (values[i] / max) : 0.0;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: FractionallySizedBox(
                      heightFactor: ratio.clamp(0.05, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: ratio > 0.6
                              ? AppColors.primary
                              : AppColors.primary.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(labels[i],
                      style: const TextStyle(
                          fontSize: 10, color: AppColors.textMedium)),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

// â”€â”€ Reports tab â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class _ReportsTab extends StatelessWidget {
  const _ReportsTab();

  @override
  Widget build(BuildContext context) {
    final items = [
      _ReportItem(
        icon: Icons.receipt_long_rounded,
        emoji: 'ðŸ“Š',
        title: 'Sales Report',
        subtitle: 'Today, this month or custom range',
        color: AppColors.primary,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SalesReportScreen()),
        ),
      ),
      _ReportItem(
        icon: Icons.account_balance_wallet_rounded,
        emoji: 'ðŸ’¸',
        title: 'Expense Report',
        subtitle: 'Category-wise expense totals',
        color: AppColors.error,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ExpenseReportScreen()),
        ),
      ),
      _ReportItem(
        icon: Icons.balance_rounded,
        emoji: 'ðŸ“ˆ',
        title: 'Sales minus Expenses',
        subtitle: 'Show the difference (not profit)',
        color: const Color(0xFF7B1FA2),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => const SalesMinusExpensesScreen()),
        ),
      ),
    ];

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final item = items[i];
        return GestureDetector(
          onTap: item.onTap,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(
                    color: AppColors.shadowColor,
                    blurRadius: 8,
                    offset: Offset(0, 3)),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(item.icon, color: item.color, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title,
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark)),
                      const SizedBox(height: 2),
                      Text(item.subtitle,
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMedium)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    color: AppColors.textLight),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ReportItem {
  const _ReportItem({
    required this.icon,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
}

// â”€â”€ Expense list as body (no own scaffold) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class ExpenseListScreenBody extends ConsumerWidget {
  const ExpenseListScreenBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenses = ref.watch(filteredExpensesProvider);
    final filter = ref.watch(expenseFilterProvider);

    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              _filterChip(
                context,
                ref,
                icon: Icons.calendar_month_rounded,
                label: _dateLabel(filter),
                onTap: () => _pickDateRange(context, ref),
              ),
              const SizedBox(width: 8),
              _filterChip(
                context,
                ref,
                icon: Icons.category_rounded,
                label: filter.category?.label ?? 'All Categories',
                onTap: () => _pickCategory(context, ref),
              ),
              if (filter.category != null || filter.from != null) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () =>
                      ref.read(expenseFilterProvider.notifier).clear(),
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
                    'â‚¹${NumberFormat('#,##,##0').format(totalExpensesPaise(expenses) / 100)}',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.error),
                  ),
                ],
              ),
            ),
          ),
        Expanded(
          child: expenses.isEmpty
              ? _emptyState(context)
              : _groupedList(context, expenses),
        ),
      ],
    );
  }

  Widget _groupedList(
      BuildContext context, List<ExpenseModel> expenses) {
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
                    '${e.category.label} Â· ${e.paymentMethod.label}',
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
                  'â‚¹${NumberFormat('#,##,##0').format(e.amountRupees)}',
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

  Widget _filterChip(BuildContext context, WidgetRef ref,
      {required IconData icon,
      required String label,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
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

  Future<void> _pickDateRange(BuildContext context, WidgetRef ref) async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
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

  Future<void> _pickCategory(BuildContext context, WidgetRef ref) async {
    final current = ref.read(expenseFilterProvider).category;
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _CategorySheet(
        selected: current,
        onPick: (cat) {
          ref.read(expenseFilterProvider.notifier).setCategory(cat);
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
                ? const Icon(Icons.check_rounded,
                    color: AppColors.primary)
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

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(message,
          textAlign: TextAlign.center,
          style: const TextStyle(
              fontSize: 13, color: AppColors.textMedium)),
    );
  }
}

