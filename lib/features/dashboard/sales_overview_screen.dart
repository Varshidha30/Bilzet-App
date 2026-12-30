import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/custom_card.dart';

class SalesOverviewScreen extends StatefulWidget {
  const SalesOverviewScreen({super.key});

  @override
  State<SalesOverviewScreen> createState() => _SalesOverviewScreenState();
}

class _SalesOverviewScreenState extends State<SalesOverviewScreen> {
  int _period = 0; // 0=Today 1=This Week 2=This Month

  static const _periods = ['Today', 'This Week', 'This Month'];

  // Sample data per period
  static const _data = [
    _PeriodData(
      totalSales: '₹42,760.00',
      growth: '+12.4%',
      totalRevenue: '₹42,760',
      totalOrders: '28',
      avgOrder: '₹1,527.14',
      grossProfit: '₹8,320.00',
      trend: [18, 25, 20, 32, 28, 40, 38, 42],
      labels: ['9AM', '11AM', '1PM', '3PM', '5PM', '7PM'],
    ),
    _PeriodData(
      totalSales: '₹2,84,320.00',
      growth: '+8.2%',
      totalRevenue: '₹2,84,320',
      totalOrders: '186',
      avgOrder: '₹1,528.60',
      grossProfit: '₹58,440.00',
      trend: [30, 42, 38, 55, 48, 62, 58],
      labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    ),
    _PeriodData(
      totalSales: '₹11,24,800.00',
      growth: '+15.6%',
      totalRevenue: '₹11,24,800',
      totalOrders: '742',
      avgOrder: '₹1,516.00',
      grossProfit: '₹2,32,600.00',
      trend: [20, 35, 28, 45, 38, 52, 48, 60, 55, 68, 62, 70],
      labels: ['1', '5', '10', '15', '20', '25', '30'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final d = _data[_period];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            const Text(
              'Sales Overview',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy),
            ),
            const SizedBox(height: 14),
            // Period toggle
            _periodToggle(),
            const SizedBox(height: 16),
            // Total sales big card
            _totalSalesCard(d),
            const SizedBox(height: 14),
            // 4 mini stat cards
            _statsGrid(d),
            const SizedBox(height: 20),
            // Trend chart
            const Text(
              'Sales Trend',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy),
            ),
            const SizedBox(height: 12),
            _trendCard(d),
          ],
        ),
      ),
    );
  }

  // ── Period toggle ─────────────────────────────────────────────────────────

  Widget _periodToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE8EFFF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: List.generate(_periods.length, (i) {
          final selected = i == _period;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _period = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  _periods[i],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppColors.textMedium,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ── Total Sales card ──────────────────────────────────────────────────────

  Widget _totalSalesCard(_PeriodData d) {
    return CustomCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total Sales',
                  style: TextStyle(
                      fontSize: 13, color: AppColors.textMedium)),
              const SizedBox(height: 6),
              Text(
                d.totalSales,
                style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy),
              ),
            ],
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.trending_up_rounded,
                    color: AppColors.success, size: 16),
                const SizedBox(width: 4),
                Text(
                  d.growth,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.success),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Stats 2×2 grid ────────────────────────────────────────────────────────

  Widget _statsGrid(_PeriodData d) {
    final items = [
      _StatItem(
          icon: Icons.currency_rupee_rounded,
          color: AppColors.primary,
          label: 'Total Revenue',
          value: d.totalRevenue),
      _StatItem(
          icon: Icons.shopping_bag_rounded,
          color: const Color(0xFF7B1FA2),
          label: 'Total Orders',
          value: d.totalOrders),
      _StatItem(
          icon: Icons.receipt_long_rounded,
          color: const Color(0xFF00897B),
          label: 'Avg. Order Value',
          value: d.avgOrder),
      _StatItem(
          icon: Icons.trending_up_rounded,
          color: const Color(0xFFF57C00),
          label: 'Gross Profit',
          value: d.grossProfit),
    ];
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _statCard(items[0])),
            const SizedBox(width: 12),
            Expanded(child: _statCard(items[1])),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _statCard(items[2])),
            const SizedBox(width: 12),
            Expanded(child: _statCard(items[3])),
          ],
        ),
      ],
    );
  }

  Widget _statCard(_StatItem s) {
    return CustomCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: s.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(s.icon, color: s.color, size: 18),
          ),
          const SizedBox(height: 10),
          Text(s.label,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textMedium)),
          const SizedBox(height: 4),
          Text(s.value,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy)),
        ],
      ),
    );
  }

  // ── Trend chart ───────────────────────────────────────────────────────────

  Widget _trendCard(_PeriodData d) {
    return CustomCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        children: [
          SizedBox(
            height: 160,
            child: CustomPaint(
              size: const Size(double.infinity, 160),
              painter: _TrendPainter(d.trend),
            ),
          ),
          const SizedBox(height: 8),
          // X-axis labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: d.labels
                .map((l) => Text(l,
                    style: const TextStyle(
                        fontSize: 10, color: AppColors.textLight)))
                .toList(),
          ),
        ],
      ),
    );
  }
}

// ── Trend chart painter ───────────────────────────────────────────────────────

class _TrendPainter extends CustomPainter {
  const _TrendPainter(this.values);
  final List<int> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final maxVal = values.reduce(math.max).toDouble();
    final minVal = values.reduce(math.min).toDouble();
    final range = (maxVal - minVal) == 0 ? 1.0 : maxVal - minVal;

    final pts = List.generate(values.length, (i) {
      final x = i / (values.length - 1) * size.width;
      final y = size.height -
          ((values[i] - minVal) / range) * size.height * 0.75 -
          size.height * 0.1;
      return Offset(x, y);
    });

    // Fill gradient under curve
    final fillPath = Path();
    fillPath.moveTo(pts.first.dx, size.height);
    for (int i = 0; i < pts.length - 1; i++) {
      final cp1 = Offset((pts[i].dx + pts[i + 1].dx) / 2, pts[i].dy);
      final cp2 = Offset((pts[i].dx + pts[i + 1].dx) / 2, pts[i + 1].dy);
      fillPath.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy,
          pts[i + 1].dx, pts[i + 1].dy);
    }
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.primary.withValues(alpha: 0.22),
          AppColors.primary.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;
    canvas.drawPath(fillPath, fillPaint);

    // Y-axis grid lines
    final gridPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (int i = 1; i <= 4; i++) {
      final y = size.height * i / 5;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Line
    final linePath = Path();
    linePath.moveTo(pts.first.dx, pts.first.dy);
    for (int i = 0; i < pts.length - 1; i++) {
      final cp1 = Offset((pts[i].dx + pts[i + 1].dx) / 2, pts[i].dy);
      final cp2 = Offset((pts[i].dx + pts[i + 1].dx) / 2, pts[i + 1].dy);
      linePath.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy,
          pts[i + 1].dx, pts[i + 1].dy);
    }

    final linePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(linePath, linePaint);

    // Dots
    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final dotBorder = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    for (final p in pts) {
      canvas.drawCircle(p, 4, dotPaint);
      canvas.drawCircle(p, 4, dotBorder);
    }
  }

  @override
  bool shouldRepaint(_TrendPainter old) => old.values != values;
}

// ── Data classes ──────────────────────────────────────────────────────────────

class _PeriodData {
  const _PeriodData({
    required this.totalSales,
    required this.growth,
    required this.totalRevenue,
    required this.totalOrders,
    required this.avgOrder,
    required this.grossProfit,
    required this.trend,
    required this.labels,
  });
  final String totalSales;
  final String growth;
  final String totalRevenue;
  final String totalOrders;
  final String avgOrder;
  final String grossProfit;
  final List<int> trend;
  final List<String> labels;
}

class _StatItem {
  const _StatItem({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final Color color;
  final String label;
  final String value;
}
