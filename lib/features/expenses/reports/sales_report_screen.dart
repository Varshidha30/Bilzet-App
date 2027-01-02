import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/custom_card.dart';
import '../../../features/invoices/providers/invoice_provider.dart';
import '../../../features/invoices/models/invoice_model.dart';

class SalesReportScreen extends ConsumerStatefulWidget {
  const SalesReportScreen({super.key});

  @override
  ConsumerState<SalesReportScreen> createState() =>
      _SalesReportScreenState();
}

class _SalesReportScreenState extends ConsumerState<SalesReportScreen> {
  int _selectedRange = 1; // 0=Today 1=This Month 2=Custom
  DateTimeRange? _customRange;

  @override
  Widget build(BuildContext context) {
    final invoices = ref.watch(invoiceProvider);
    final filtered = _filterInvoices(invoices);
    final totalSales = filtered.fold<int>(
        0, (s, inv) => s + inv.grandTotalPaise);
    final prevTotal = _prevTotal(invoices);
    final pctChange = prevTotal > 0
        ? ((totalSales - prevTotal) / prevTotal * 100)
        : 0.0;

    // Daily breakdown
    final Map<String, int> dailyMap = {};
    for (final inv in filtered) {
      final key = DateFormat('dd MMM').format(inv.date);
      dailyMap[key] = (dailyMap[key] ?? 0) + inv.grandTotalPaise;
    }
    final dailyKeys = dailyMap.keys.toList();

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
        title: const Text('Sales Report',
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
            // Total sales card
            CustomCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Sales',
                            style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textMedium)),
                        const SizedBox(height: 4),
                        Text(
                          '₹${NumberFormat('#,##,##0').format(totalSales / 100)}',
                          style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy),
                        ),
                        if (prevTotal > 0) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                pctChange >= 0
                                    ? Icons.arrow_upward_rounded
                                    : Icons.arrow_downward_rounded,
                                color: pctChange >= 0
                                    ? AppColors.success
                                    : AppColors.error,
                                size: 14,
                              ),
                              Text(
                                '${pctChange.abs().toStringAsFixed(1)}% vs last month',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: pctChange >= 0
                                        ? AppColors.success
                                        : AppColors.error,
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.trending_up_rounded,
                        color: AppColors.primary, size: 28),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('Daily Sales',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy)),
            const SizedBox(height: 10),
            if (dailyKeys.isEmpty)
              _noData('No sales in this period.')
            else
              ...dailyKeys.map((k) => _dailyRow(k, dailyMap[k]!)),
            const SizedBox(height: 20),
            // Invoice stats
            Row(
              children: [
                _statCard('Total Invoices',
                    '${filtered.length}',
                    Icons.receipt_long_rounded, AppColors.primary),
                const SizedBox(width: 10),
                _statCard(
                    'Total Qty Sold',
                    '${filtered.fold<int>(0, (s, inv) => s + inv.items.fold(0, (ss, it) => ss + it.qty))}',
                    Icons.inventory_2_rounded,
                    const Color(0xFF00897B)),
              ],
            ),
            const SizedBox(height: 10),
            _statCard(
                'Avg Invoice Value',
                filtered.isEmpty
                    ? '₹0'
                    : '₹${NumberFormat('#,##,##0.00').format(totalSales / filtered.length / 100)}',
                Icons.bar_chart_rounded,
                const Color(0xFFF57C00)),
          ],
        ),
      ),
    );
  }

  List<InvoiceModel> _filterInvoices(List<InvoiceModel> invoices) {
    final now = DateTime.now();
    switch (_selectedRange) {
      case 0: // Today
        return invoices
            .where((inv) =>
                inv.date.year == now.year &&
                inv.date.month == now.month &&
                inv.date.day == now.day)
            .toList();
      case 1: // This month
        return invoices
            .where((inv) =>
                inv.date.year == now.year &&
                inv.date.month == now.month)
            .toList();
      case 2: // Custom
        if (_customRange == null) return [];
        return invoices
            .where((inv) =>
                !inv.date.isBefore(_customRange!.start) &&
                !inv.date.isAfter(
                    _customRange!.end.add(const Duration(days: 1))))
            .toList();
      default:
        return invoices;
    }
  }

  int _prevTotal(List<InvoiceModel> invoices) {
    if (_selectedRange != 1) return 0;
    final now = DateTime.now();
    final prevMonth = now.month == 1
        ? DateTime(now.year - 1, 12)
        : DateTime(now.year, now.month - 1);
    return invoices
        .where((inv) =>
            inv.date.year == prevMonth.year &&
            inv.date.month == prevMonth.month)
        .fold<int>(0, (s, inv) => s + inv.grandTotalPaise);
  }

  Widget _rangeTabs(BuildContext context) {
    const labels = ['Today', 'This Month', 'Custom'];
    return Row(
      children: List.generate(labels.length, (i) {
        final sel = i == _selectedRange;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () async {
              if (i == 2) {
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
              } else {
                setState(() => _selectedRange = i);
              }
            },
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: sel ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: sel ? AppColors.primary : const Color(0xFFDDE1E8)),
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

  Widget _dailyRow(String label, int paise) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.calendar_today_rounded,
                color: AppColors.primary, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textDark)),
          ),
          Text(
            '₹${NumberFormat('#,##,##0').format(paise / 100)}',
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.navy),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: CustomCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.navy)),
                  Text(label,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textMedium)),
                ],
              ),
            ),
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
