import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/fleet_data_service.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.sectionAlt,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildKpiGrid(context),
            const SizedBox(height: 24),
            _buildChartsRow(context),
            const SizedBox(height: 24),
            _buildBottomChartsRow(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('Admin Dashboard',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              SizedBox(height: 4),
              Text('Fleet performance overview — Dec 2024 to Mar 2025',
                  style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primarySurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.primary.withOpacity(0.3)),
          ),
          child: const Row(
            children: [
              Icon(Icons.calendar_month_rounded, size: 16, color: AppColors.primary),
              SizedBox(width: 6),
              Text('Dec 2024 – Mar 2025',
                  style: TextStyle(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1, end: 0);
  }

  Widget _buildKpiGrid(BuildContext context) {
    final svc = FleetDataService.instance;
    final cards = [
      _KpiData('Total Vehicles', '${svc.totalVehicles}', Icons.directions_car_rounded, AppColors.primary, 'All registered EVs'),
      _KpiData('Working', '${svc.workingVehicles}', Icons.check_circle_rounded, AppColors.accentGreen, 'On the road'),
      _KpiData('In Garage', '${svc.garageVehicles}', Icons.build_rounded, const Color(0xFFFF9800), 'Maintenance'),
      _KpiData('Charging', '${svc.chargingVehicles}', Icons.bolt_rounded, AppColors.accent, 'Currently charging'),
      _KpiData('Total Revenue', '₹${(svc.totalRevenue / 100000).toStringAsFixed(1)}L', Icons.trending_up_rounded, AppColors.accentGreen, 'Gross income'),
      _KpiData('Total Expense', '₹${(svc.totalExpense / 100000).toStringAsFixed(1)}L', Icons.trending_down_rounded, AppColors.error, 'All costs'),
      _KpiData('Net Profit/Loss', '₹${(svc.netProfit / 100000).toStringAsFixed(1)}L', Icons.account_balance_wallet_rounded, AppColors.error, 'Revenue − Expense'),
    ];

    return LayoutBuilder(builder: (context, constraints) {
      final crossCount = constraints.maxWidth > 900 ? 4 : constraints.maxWidth > 600 ? 3 : 2;
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.6,
        ),
        itemCount: cards.length,
        itemBuilder: (context, i) => _KpiCard(data: cards[i], index: i),
      );
    });
  }

  Widget _buildChartsRow(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 700) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _VehicleStatusPieChart()),
            const SizedBox(width: 16),
            Expanded(child: _VehiclesByCompanyChart()),
          ],
        );
      }
      return Column(children: [
        _VehicleStatusPieChart(),
        const SizedBox(height: 16),
        _VehiclesByCompanyChart(),
      ]);
    });
  }

  Widget _buildBottomChartsRow(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 700) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _RevenueVsExpenseChart()),
            const SizedBox(width: 16),
            Expanded(child: _Top10DriversChart()),
          ],
        );
      }
      return Column(children: [
        _RevenueVsExpenseChart(),
        const SizedBox(height: 16),
        _Top10DriversChart(),
      ]);
    });
  }
}

// ── KPI Data model ─────────────────────────────────────────────────────────────
class _KpiData {
  final String title, value, subtitle;
  final IconData icon;
  final Color color;
  const _KpiData(this.title, this.value, this.icon, this.color, this.subtitle);
}

// ── KPI Card ───────────────────────────────────────────────────────────────────
class _KpiCard extends StatelessWidget {
  final _KpiData data;
  final int index;
  const _KpiCard({required this.data, required this.index});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(color: data.color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
              child: Icon(data.icon, color: data.color, size: 18),
            ),
            Icon(Icons.more_horiz_rounded, color: AppColors.textMuted, size: 16),
          ]),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(data.value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: data.color)),
            const SizedBox(height: 2),
            Text(data.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            Text(data.subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
          ]),
        ],
      ),
    ).animate(delay: Duration(milliseconds: index * 80)).fadeIn().scale(begin: const Offset(0.95, 0.95));
  }
}

// ── Pie Chart ──────────────────────────────────────────────────────────────────
class _VehicleStatusPieChart extends StatefulWidget {
  @override
  State<_VehicleStatusPieChart> createState() => _VehicleStatusPieChartState();
}

class _VehicleStatusPieChartState extends State<_VehicleStatusPieChart> {
  int _touched = -1;

  @override
  Widget build(BuildContext context) {
    final svc = FleetDataService.instance;
    final statusEntries = [
      {'label': 'Working', 'value': svc.workingVehicles.toDouble(), 'color': AppColors.accentGreen},
      {'label': 'Charging', 'value': svc.chargingVehicles.toDouble(), 'color': AppColors.accent},
      {'label': 'Garage', 'value': svc.garageVehicles.toDouble(), 'color': const Color(0xFFFF9800)},
    ]..sort((a, b) => (b['value'] as double).compareTo(a['value'] as double));

    return _ChartCard(
      title: 'Vehicle Status',
      subtitle: 'Working / Garage / Charging',
      child: SizedBox(height: 220, child: Row(children: [
        Expanded(
          child: PieChart(PieChartData(
            pieTouchData: PieTouchData(touchCallback: (e, r) {
              setState(() => _touched = r?.touchedSection?.touchedSectionIndex ?? -1);
            }),
            sections: statusEntries.asMap().entries.map((entry) {
              final idx = entry.key;
              final value = entry.value['value'] as double;
              final color = entry.value['color'] as Color;
              return _section(value, color, idx);
            }).toList(),
            centerSpaceRadius: 45,
            sectionsSpace: 3,
          )),
        ),
        const SizedBox(width: 16),
        Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final entry in statusEntries) ...[
            _Leg(entry['color'] as Color, entry['label'] as String, '${(entry['value'] as double).toInt()}'),
            const SizedBox(height: 12),
          ],
        ]),
      ])),
    );
  }

  PieChartSectionData _section(double v, Color c, int i) => PieChartSectionData(
    value: v, color: c,
    radius: i == _touched ? 58 : 50,
    title: '${v.toInt()}',
    titleStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
  );
}

class _Leg extends StatelessWidget {
  final Color color;
  final String label, value;
  const _Leg(this.color, this.label, this.value);
  @override
  Widget build(BuildContext context) => Row(children: [
    Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
    const SizedBox(width: 8),
    Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
    const SizedBox(width: 6),
    Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
  ]);
}

// ── Vehicles by Company Bar ────────────────────────────────────────────────────
class _VehiclesByCompanyChart extends StatelessWidget {
  static const _colors = [Color(0xFF1A6BFF), Color(0xFF00B4D8), Color(0xFF00C853)];

  @override
  Widget build(BuildContext context) {
    final companyCounts = FleetDataService.instance.vehicleCountByCompany.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxY = companyCounts.isEmpty ? 1.0 : companyCounts.first.value.toDouble() + 4;

    return _ChartCard(
      title: 'Vehicles by Company',
      subtitle: 'Fleet distribution',
      child: SizedBox(height: 220, child: BarChart(BarChartData(
        maxY: maxY,
        barGroups: companyCounts.asMap().entries.map((entry) {
          final idx = entry.key;
          final item = entry.value;
          return BarChartGroupData(x: idx, barRods: [
            BarChartRodData(toY: item.value.toDouble(), color: _colors[idx % _colors.length], width: 32, borderRadius: BorderRadius.circular(6)),
          ]);
        }).toList(),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28,
              getTitlesWidget: (v, m) => Text('${v.toInt()}', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)))),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true,
              getTitlesWidget: (v, m) {
                final i = v.toInt();
                if (i < 0 || i >= companyCounts.length) return const SizedBox.shrink();
                return Padding(padding: const EdgeInsets.only(top: 6),
                    child: Text(companyCounts[i].key, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w600)));
              })),
        ),
        gridData: FlGridData(show: true, drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => FlLine(color: AppColors.borderColor, strokeWidth: 1)),
        borderData: FlBorderData(show: false),
      ))),
    );
  }
}

// ── Revenue vs Expense Line ────────────────────────────────────────────────────
class _RevenueVsExpenseChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final months = FleetDataService.instance.monthlyFinancials;
    final revenuePoints = months.map((m) => m.revenue / 1000).toList();
    final expensePoints = months.map((m) => m.expense / 1000).toList();
    final maxPoint = [0.0, ...revenuePoints, ...expensePoints].fold<double>(0.0, (maxVal, item) => item > maxVal ? item : maxVal);
    final maxY = maxPoint <= 0 ? 1.0 : maxPoint * 1.15;

    return _ChartCard(
      title: 'Revenue vs Expense',
      subtitle: 'Monthly trend (₹ Thousands)',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          _Leg(AppColors.accentGreen, 'Revenue', ''),
          const SizedBox(width: 16),
          _Leg(AppColors.error, 'Expense', ''),
        ]),
        const SizedBox(height: 12),
        SizedBox(height: 190, child: LineChart(LineChartData(
          minY: 0,
          maxY: maxY,
          lineBarsData: [
            LineChartBarData(
              spots: revenuePoints.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
              isCurved: true, color: AppColors.accentGreen, barWidth: 2.5,
              dotData: FlDotData(show: true, getDotPainter: (_, __, ___, ____) =>
                  FlDotCirclePainter(radius: 4, color: AppColors.accentGreen, strokeColor: Colors.white, strokeWidth: 2)),
              belowBarData: BarAreaData(show: true, color: AppColors.accentGreen.withOpacity(0.08)),
            ),
            LineChartBarData(
              spots: expensePoints.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
              isCurved: true, color: AppColors.error, barWidth: 2.5,
              dotData: FlDotData(show: true, getDotPainter: (_, __, ___, ____) =>
                  FlDotCirclePainter(radius: 4, color: AppColors.error, strokeColor: Colors.white, strokeWidth: 2)),
              belowBarData: BarAreaData(show: true, color: AppColors.error.withOpacity(0.06)),
            ),
          ],
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 34,
                getTitlesWidget: (v, m) => Text('₹${v.toStringAsFixed(0)}k', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)))),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true,
                getTitlesWidget: (v, m) {
                  final idx = v.toInt();
                  if (idx < 0 || idx >= months.length) return const SizedBox.shrink();
                  return Padding(padding: const EdgeInsets.only(top: 6),
                      child: Text(months[idx].month, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)));
                })),
          ),
          gridData: FlGridData(show: true, drawVerticalLine: false,
              getDrawingHorizontalLine: (_) => FlLine(color: AppColors.borderColor, strokeWidth: 1)),
          borderData: FlBorderData(show: false),
        ))),
      ]),
    );
  }
}

// ── Top 10 Drivers ─────────────────────────────────────────────────────────────
class _Top10DriversChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final top10 = ([...FleetDataService.instance.drivers]
      ..sort((a, b) => b.totalRevenue.compareTo(a.totalRevenue)))
      .take(10).toList();
    final maxY = top10.isEmpty ? 1.0 : top10.first.totalRevenue * 1.2;

    return _ChartCard(
      title: 'Top 10 Drivers by Revenue',
      subtitle: 'INR',
      child: SizedBox(height: 220, child: BarChart(BarChartData(
        maxY: maxY,
        barGroups: top10.asMap().entries.map((e) => BarChartGroupData(x: e.key, barRods: [
          BarChartRodData(toY: e.value.totalRevenue,
              color: AppColors.primary.withOpacity(0.65 + e.key * 0.03),
              width: 14, borderRadius: BorderRadius.circular(4)),
        ])).toList(),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40,
              getTitlesWidget: (v, m) => Text('₹${(v / 1000).toStringAsFixed(0)}k',
                  style: const TextStyle(fontSize: 9, color: AppColors.textMuted)))),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true,
              getTitlesWidget: (v, m) {
                final idx = v.toInt();
                if (idx < 0 || idx >= top10.length) return const SizedBox.shrink();
                return Padding(padding: const EdgeInsets.only(top: 4),
                    child: Text(top10[idx].name.split(' ').first,
                        style: const TextStyle(fontSize: 9, color: AppColors.textSecondary)));
              })),
        ),
        gridData: FlGridData(show: true, drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => FlLine(color: AppColors.borderColor, strokeWidth: 1)),
        borderData: FlBorderData(show: false),
      ))),
    );
  }
}

// ── Chart Card wrapper ─────────────────────────────────────────────────────────
class _ChartCard extends StatelessWidget {
  final String title, subtitle;
  final Widget child;
  const _ChartCard({required this.title, required this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 2),
        Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        const SizedBox(height: 16),
        child,
      ]),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.05, end: 0);
  }
}
