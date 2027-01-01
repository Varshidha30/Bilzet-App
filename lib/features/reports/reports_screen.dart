import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/custom_card.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  static const _reports = [
    _ReportItem(Icons.receipt_long_rounded, 'Sales Report',
        'Daily, weekly & monthly sales', Color(0xFF1565D8)),
    _ReportItem(Icons.people_alt_rounded, 'Customer Report',
        'Top customers & activity', Color(0xFF7B1FA2)),
    _ReportItem(Icons.inventory_2_rounded, 'Stock Report',
        'Inventory levels & low stock', Color(0xFF00897B)),
    _ReportItem(Icons.trending_up_rounded, 'GST Report',
        'CGST, SGST & tax summary', Color(0xFFF57C00)),
    _ReportItem(Icons.bar_chart_rounded, 'Profit & Loss', 'Revenue vs expenses',
        Color(0xFFE53935)),
    _ReportItem(Icons.local_shipping_rounded, 'Purchase Report',
        'Supplier & purchase history', Color(0xFF0097A7)),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Reports',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy)),
            const SizedBox(height: 4),
            const Text('Sales, GST & business reports',
                style: TextStyle(fontSize: 13, color: AppColors.textMedium)),
            const SizedBox(height: 16),
            // Summary cards row
            Row(
              children: [
                Expanded(
                    child: _summaryCard('This Month', '₹11,24,800',
                        Icons.calendar_month_rounded, AppColors.primary)),
                const SizedBox(width: 12),
                Expanded(
                    child: _summaryCard('This Week', '₹2,84,320',
                        Icons.date_range_rounded, const Color(0xFF00897B))),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Report Categories',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy)),
            const SizedBox(height: 12),
            ..._reports.map(_reportTile),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard(String label, String value, IconData icon, Color color) {
    return CustomCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(label,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textMedium)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy)),
        ],
      ),
    );
  }

  Widget _reportTile(_ReportItem r) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: CustomCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: r.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(r.icon, color: r.color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.title,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark)),
                  const SizedBox(height: 2),
                  Text(r.subtitle,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textMedium)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textLight, size: 20),
          ],
        ),
      ),
    );
  }
}

class _ReportItem {
  const _ReportItem(this.icon, this.title, this.subtitle, this.color);
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
}
