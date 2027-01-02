import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/custom_card.dart';
import '../models/expense_model.dart';
import '../providers/expense_provider.dart';

class ExpenseReportScreen extends ConsumerStatefulWidget {
  const ExpenseReportScreen({super.key});

  @override
  ConsumerState<ExpenseReportScreen> createState() =>
      _ExpenseReportScreenState();
}

class _ExpenseReportScreenState
    extends ConsumerState<ExpenseReportScreen> {
  int _selectedRange = 1; // 0=Today 1=This Month 2=Custom
  DateTimeRange? _customRange;

  static const _colors = [
    Color(0xFF1565D8),
    Color(0xFFE53935),
    Color(0xFF00897B),
    Color(0xFF7B1FA2),
    Color(0xFFF57C00),
    Color(0xFF0097A7),
    Color(0xFF558B2F),
    Color(0xFF37474F),
    Color(0xFFAD1457),
  ];

  @override
  Widget build(BuildContext context) {
    final expenses = ref.watch(expenseProvider);
    final filtered = _filterExpenses(expenses);
    final total = totalExpensesPaise(filtered);
    final catTotals = categoryTotals(filtered);
    final sorted = catTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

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
        title: const Text('Expense Report',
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
            // Range selector
            _rangeSelector(context),
            const SizedBox(height: 16),
            // Total expenses card
            CustomCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Expenses',
                            style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textMedium)),
                        const SizedBox(height: 4),
                        Text(
                          '₹${NumberFormat('#,##,##0').format(total / 100)}',
                          style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: AppColors.error),
                        ),
                      ],
                    ),
                  ),
                  // Pie chart placeholder
                  _PieChart(data: sorted, total: total),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('Category Wise Expenses',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy)),
            const SizedBox(height: 10),
            if (sorted.isEmpty)
              _noData('No expenses in this period.')
            else
              ...sorted.asMap().entries.map((entry) {
                final i = entry.key;
                final e = entry.value;
                return _categoryRow(
                    e.key, e.value, total, _colors[i % _colors.length]);
              }),
          ],
        ),
      ),
    );
  }

  List<ExpenseModel> _filterExpenses(List<ExpenseModel> expenses) {
    final now = DateTime.now();
    switch (_selectedRange) {
      case 0:
        return expenses
            .where((e) =>
                e.date.year == now.year &&
                e.date.month == now.month &&
                e.date.day == now.day)
            .toList();
      case 1:
        return expenses
            .where((e) =>
                e.date.year == now.year && e.date.month == now.month)
            .toList();
      case 2:
        if (_customRange == null) return [];
        return expenses
            .where((e) =>
                !e.date.isBefore(_customRange!.start) &&
                !e.date.isAfter(
                    _customRange!.end.add(const Duration(days: 1))))
            .toList();
      default:
        return expenses;
    }
  }

  Widget _rangeSelector(BuildContext context) {
    const labels = ['Today', 'This Month', 'Custom'];
    return DropdownButton<int>(
      value: _selectedRange,
      underline: const SizedBox(),
      icon: const Icon(Icons.keyboard_arrow_down_rounded,
          color: AppColors.textMedium),
      style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark),
      items: List.generate(
          labels.length,
          (i) => DropdownMenuItem(
              value: i, child: Text(labels[i]))),
      onChanged: (val) async {
        if (val == 2) {
          final range = await showDateRangePicker(
            context: context,
            firstDate: DateTime(2020),
            lastDate: DateTime.now(),
            builder: (c, child) => Theme(
              data: Theme.of(c).copyWith(
                colorScheme: const ColorScheme.light(
                    primary: AppColors.primary),
              ),
              child: child!,
            ),
          );
          if (range != null) {
            setState(() {
              _selectedRange = 2;
              _customRange = range;
            });
          }
        } else if (val != null) {
          setState(() => _selectedRange = val);
        }
      },
    );
  }

  Widget _categoryRow(
      ExpenseCategory cat, int paise, int total, Color color) {
    final pct = total > 0 ? (paise / total * 100) : 0.0;
    return GestureDetector(
      onTap: () {}, // future: drill down
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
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
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(cat.emoji,
                  style: const TextStyle(fontSize: 18)),
            ),
            const SizedBox(width: 12),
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
                        '₹${NumberFormat('#,##,##0').format(paise / 100)}',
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
                      value: (pct / 100).clamp(0.0, 1.0),
                      minHeight: 5,
                      backgroundColor:
                          color.withValues(alpha: 0.1),
                      valueColor: AlwaysStoppedAnimation(color),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text('${pct.toStringAsFixed(0)}%',
                      style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMedium)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textLight, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _noData(String msg) {
    return Container(
      padding: const EdgeInsets.all(24),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(msg,
          style: const TextStyle(
              fontSize: 14, color: AppColors.textMedium)),
    );
  }
}

// ── Simple pie chart drawn with CustomPaint ───────────────────────────────────

class _PieChart extends StatelessWidget {
  const _PieChart({required this.data, required this.total});
  final List<MapEntry<ExpenseCategory, int>> data;
  final int total;

  static const _colors = [
    Color(0xFF1565D8),
    Color(0xFFE53935),
    Color(0xFF00897B),
    Color(0xFF7B1FA2),
    Color(0xFFF57C00),
    Color(0xFF0097A7),
    Color(0xFF558B2F),
    Color(0xFF37474F),
    Color(0xFFAD1457),
  ];

  @override
  Widget build(BuildContext context) {
    if (total == 0) return const SizedBox(width: 80, height: 80);
    return SizedBox(
      width: 80,
      height: 80,
      child: CustomPaint(
        painter: _PiePainter(data: data, total: total, colors: _colors),
      ),
    );
  }
}

class _PiePainter extends CustomPainter {
  _PiePainter(
      {required this.data, required this.total, required this.colors});
  final List<MapEntry<ExpenseCategory, int>> data;
  final int total;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    double startAngle = -3.14159 / 2;
    for (var i = 0; i < data.length; i++) {
      final sweep = data[i].value / total * 2 * 3.14159;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        true,
        Paint()..color = colors[i % colors.length],
      );
      startAngle += sweep;
    }
    // White hole for donut
    canvas.drawCircle(center, radius * 0.55,
        Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}
