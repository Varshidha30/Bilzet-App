import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/custom_card.dart';
import '../../../features/invoices/providers/invoice_provider.dart';
import '../providers/expense_provider.dart';

class SalesMinusExpensesScreen extends ConsumerStatefulWidget {
  const SalesMinusExpensesScreen({super.key});

  @override
  ConsumerState<SalesMinusExpensesScreen> createState() =>
      _SalesMinusExpensesScreenState();
}

class _SalesMinusExpensesScreenState
    extends ConsumerState<SalesMinusExpensesScreen> {
  int _rangeIndex = 1; // 0=Today 1=This Month
  DateTimeRange? _customRange;

  @override
  Widget build(BuildContext context) {
    final invoices = ref.watch(invoiceProvider);
    final expenses = ref.watch(expenseProvider);
    final now = DateTime.now();

    bool inRange(DateTime date) {
      switch (_rangeIndex) {
        case 0:
          return date.year == now.year &&
              date.month == now.month &&
              date.day == now.day;
        case 1:
          return date.year == now.year && date.month == now.month;
        case 2:
          if (_customRange == null) return false;
          return !date.isBefore(_customRange!.start) &&
              !date.isAfter(
                  _customRange!.end.add(const Duration(days: 1)));
        default:
          return true;
      }
    }

    final totalSales = invoices
        .where((inv) => inRange(inv.date))
        .fold<int>(0, (s, inv) => s + inv.grandTotalPaise);
    final totalExp = expenses
        .where((e) => inRange(e.date))
        .fold<int>(0, (s, e) => s + e.amountPaise);
    final diff = totalSales - totalExp;

    // Chart data for 30 days
    final last30 = List.generate(30, (i) {
      final d = now.subtract(Duration(days: 29 - i));
      final sales = invoices
          .where((inv) =>
              inv.date.year == d.year &&
              inv.date.month == d.month &&
              inv.date.day == d.day)
          .fold<int>(0, (s, inv) => s + inv.grandTotalPaise);
      final exp = expenses
          .where((e) =>
              e.date.year == d.year &&
              e.date.month == d.month &&
              e.date.day == d.day)
          .fold<int>(0, (s, e) => s + e.amountPaise);
      return _DayData(
          day: i + 1, sales: sales / 100, expenses: exp / 100);
    });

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
        title: const Text('Sales minus Expenses',
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.navy)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Range tabs
            _rangeTabs(context),
            const SizedBox(height: 16),
            // Cards
            Row(
              children: [
                _statCard('Total Sales',
                    'â‚¹${NumberFormat('#,##,##0').format(totalSales / 100)}',
                    AppColors.success, const Color(0xFFE8F5E9)),
                const SizedBox(width: 10),
                _statCard('Total Expenses',
                    'â‚¹${NumberFormat('#,##,##0').format(totalExp / 100)}',
                    AppColors.error, const Color(0xFFFFEBEE)),
              ],
            ),
            const SizedBox(height: 10),
            _diffCard(diff),
            const SizedBox(height: 16),
            // Info banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded,
                      color: AppColors.primary, size: 18),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'This is Sales minus Expenses. This is not Profit, as product cost is not included.',
                      style: TextStyle(
                          fontSize: 12, color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Chart
            const Text('Sales vs Expenses',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy)),
            const SizedBox(height: 4),
            Row(
              children: [
                _legend(AppColors.primary, 'Sales'),
                const SizedBox(width: 12),
                _legend(AppColors.error, 'Expenses'),
              ],
            ),
            const SizedBox(height: 10),
            CustomCard(
              padding: const EdgeInsets.all(14),
              child: _DualBarChart(data: last30),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rangeTabs(BuildContext context) {
    const labels = ['Today', 'This Month'];
    return Row(
      children: List.generate(labels.length, (i) {
        final sel = i == _rangeIndex;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => setState(() => _rangeIndex = i),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: sel ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: sel
                        ? AppColors.primary
                        : const Color(0xFFDDE1E8)),
              ),
              child: Text(
                labels[i],
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: sel ? Colors.white : AppColors.textMedium),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _statCard(String label, String value, Color color, Color bg) {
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
            Text(value,
                style: TextStyle(
                    fontSize: 18,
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

  Widget _diffCard(int diffPaise) {
    final positive = diffPaise >= 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: positive
            ? AppColors.primary.withValues(alpha: 0.08)
            : const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
              positive
                  ? Icons.balance_rounded
                  : Icons.warning_amber_rounded,
              color:
                  positive ? AppColors.primary : AppColors.error,
              size: 22),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sales - Expenses',
                style: TextStyle(
                    fontSize: 12,
                    color: positive
                        ? AppColors.primary
                        : AppColors.error),
              ),
              Text(
                'â‚¹${NumberFormat('#,##,##0').format(diffPaise.abs() / 100)}',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: positive
                        ? AppColors.primary
                        : AppColors.error),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            width: 10,
            height: 10,
            decoration:
                BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(label,
            style: const TextStyle(
                fontSize: 11, color: AppColors.textMedium)),
      ],
    );
  }
}

class _DayData {
  const _DayData(
      {required this.day,
      required this.sales,
      required this.expenses});
  final int day;
  final double sales;
  final double expenses;
}

class _DualBarChart extends StatelessWidget {
  const _DualBarChart({required this.data});
  final List<_DayData> data;

  @override
  Widget build(BuildContext context) {
    final maxVal = data.fold(
        0.0, (m, d) => [m, d.sales, d.expenses].reduce((a, b) => a > b ? a : b));

    // Show last 10 days only for readability
    final recent = data.length > 10 ? data.sublist(data.length - 10) : data;

    return SizedBox(
      height: 120,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: recent.map((d) {
          final sRatio = maxVal > 0 ? (d.sales / maxVal) : 0.0;
          final eRatio = maxVal > 0 ? (d.expenses / maxVal) : 0.0;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: FractionallySizedBox(
                          heightFactor: sRatio.clamp(0.02, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 1),
                      Expanded(
                        child: FractionallySizedBox(
                          heightFactor: eRatio.clamp(0.02, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${d.day}',
                      style: const TextStyle(
                          fontSize: 9, color: AppColors.textMedium)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}


