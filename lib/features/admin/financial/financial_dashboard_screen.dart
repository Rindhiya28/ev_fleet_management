import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/fleet_data_service.dart';

class FinancialDashboardScreen extends StatelessWidget {
  const FinancialDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FleetDataService.instance;
    return Scaffold(
      backgroundColor: AppColors.sectionAlt,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Financial Dashboard', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          const Text('Revenue, expense, and profit trends for the EV fleet.', style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
          const SizedBox(height: 20),
          _buildKpiRow(service),
          const SizedBox(height: 24),
          _buildCharts(service),
        ]),
      ),
    );
  }

  Widget _buildKpiRow(FleetDataService service) {
    return Row(children: [
      Expanded(child: _FinanceCard(title: 'Total Revenue', value: '₹${service.totalRevenue.toStringAsFixed(0)}', color: AppColors.accentGreen)),
      const SizedBox(width: 16),
      Expanded(child: _FinanceCard(title: 'Total Expense', value: '₹${service.totalExpense.toStringAsFixed(0)}', color: AppColors.error)),
      const SizedBox(width: 16),
      Expanded(child: _FinanceCard(title: 'Total Profit', value: '₹${service.netProfit.toStringAsFixed(0)}', color: service.netProfit >= 0 ? AppColors.accentGreen : AppColors.error)),
    ]);
  }

  Widget _buildCharts(FleetDataService service) {
    return Column(children: [
      LayoutBuilder(builder: (context, constraints) {
        if (constraints.maxWidth > 1000) {
          return Row(children: [
            Expanded(child: Column(children: [const SizedBox(height: 8), _buildCompanyRevenueChart(service), const SizedBox(height: 24), _buildExpenseBreakdownChart(service)])),
            const SizedBox(width: 16),
            Expanded(child: _buildProfitTrendChart(service)),
          ]);
        }
        return Column(children: [
          _buildCompanyRevenueChart(service),
          const SizedBox(height: 24),
          _buildExpenseBreakdownChart(service),
          const SizedBox(height: 24),
          _buildProfitTrendChart(service),
        ]);
      }),
      const SizedBox(height: 24),
      _buildVehicleIncomeChart(service),
      const SizedBox(height: 24),
      _buildOverspeedChart(service),
      const SizedBox(height: 24),
      LayoutBuilder(builder: (context, constraints) {
        if (constraints.maxWidth > 900) {
          return Row(children: [
            Expanded(child: _buildChargingSummaryCard(service)),
            const SizedBox(width: 16),
            Expanded(child: _buildCarCostBreakdownCard(service, 'KA02KL0020')),
          ]);
        }
        return Column(children: [
          _buildChargingSummaryCard(service),
          const SizedBox(height: 24),
          _buildCarCostBreakdownCard(service, 'KA02KL0020'),
        ]);
      }),
    ]);
  }

  Widget _buildCompanyRevenueChart(FleetDataService service) {
    final revenue = service.revenueByCompany.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value)); // ✅ descending by revenue
    return _ChartCard(title: 'Revenue by Company', subtitle: 'INR lakh equivalents', child: SizedBox(height: 260, child: BarChart(BarChartData(
      maxY: revenue.map((e) => e.value / 100000).reduce((a, b) => a > b ? a : b) + 2,
      barGroups: revenue.asMap().entries.map((entry) {
        final idx = entry.key;
        return BarChartGroupData(x: idx, barRods: [BarChartRodData(toY: entry.value.value / 100000, width: 22, borderRadius: BorderRadius.circular(6), color: AppColors.primary.withOpacity(0.7 + idx * 0.08))]);
      }).toList(),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 34, getTitlesWidget: (v, meta) => Text('${v.toInt()}L', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)))),
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, meta) {
          final idx = v.toInt();
          if (idx < 0 || idx >= revenue.length) return const SizedBox.shrink();
          return Padding(padding: const EdgeInsets.only(top: 6), child: Text(revenue[idx].key.replaceAll('EV Motors', ''), style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)));
        })),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (_) => FlLine(color: AppColors.borderColor, strokeWidth: 1)),
      borderData: FlBorderData(show: false),
    ))));
  }

  Widget _buildExpenseBreakdownChart(FleetDataService service) {
    final breakdown = service.expenseBreakdown.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value)); // ✅ descending by expense share
    final colors = [AppColors.accentGreen, AppColors.accent, AppColors.error];
    final legendItems = breakdown.asMap().entries.map((entry) {
      final idx = entry.key;
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(children: [
          Container(width: 12, height: 12, decoration: BoxDecoration(color: colors[idx % colors.length], borderRadius: BorderRadius.circular(4))),
          const SizedBox(width: 10),
          Text(entry.value.key, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
          const SizedBox(width: 10),
          Text('${(entry.value.value * 100).toStringAsFixed(0)}%', style: const TextStyle(color: AppColors.textSecondary)),
        ]),
      );
    }).toList();

    return _ChartCard(
      title: 'Expense Breakdown',
      subtitle: 'Charging / Maintenance / Penalty',
      child: SizedBox(
        height: 260,
        child: Row(children: [
          Expanded(
            child: PieChart(PieChartData(
              sections: breakdown.asMap().entries.map((entry) {
                final idx = entry.key;
                final value = entry.value.value;
                return PieChartSectionData(
                  value: value,
                  color: colors[idx % colors.length],
                  radius: 55,
                  title: '${(value * 100).toInt()}%',
                  titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
                );
              }).toList(),
              centerSpaceRadius: 36,
              sectionsSpace: 4,
            )),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: legendItems),
          ),
        ]),
      ),
    );
  }

  Widget _buildProfitTrendChart(FleetDataService service) {
    // ✅ FIX 1: Aggregate raw monthly entries into one data point per unique month
    final rawMonths = service.monthlyFinancials;
    final Map<String, _AggregatedMonth> aggregated = {};
    for (final m in rawMonths) {
      if (aggregated.containsKey(m.month)) {
        aggregated[m.month] = _AggregatedMonth(
          month: m.month,
          revenue: aggregated[m.month]!.revenue + m.revenue,
          expense: aggregated[m.month]!.expense + m.expense,
        );
      } else {
        aggregated[m.month] = _AggregatedMonth(
          month: m.month,
          revenue: m.revenue,
          expense: m.expense,
        );
      }
    }
    final months = aggregated.values.toList();

    // ✅ FIX 2: Compute dynamic minY/maxY from actual data instead of hard-coded 10/20
    final allValues = [
      ...months.map((m) => m.revenue / 100000),
      ...months.map((m) => m.expense / 100000),
    ];
    final minY = allValues.isEmpty
        ? 0.0
        : (allValues.reduce((a, b) => a < b ? a : b) - 2).clamp(0.0, double.infinity);
    final maxY = allValues.isEmpty
        ? 20.0
        : allValues.reduce((a, b) => a > b ? a : b) + 2;

    return _ChartCard(
      title: 'Profit Trend',
      subtitle: 'Revenue minus expense by month',
      child: SizedBox(
        height: 290,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: const [
            _Legend(color: AppColors.accentGreen, label: 'Revenue'),
            SizedBox(width: 16),
            _Legend(color: AppColors.error, label: 'Expense'),
          ]),
          const SizedBox(height: 16),
          Expanded(
            child: LineChart(LineChartData(
              minY: minY,
              maxY: maxY,
              lineBarsData: [
                LineChartBarData(
                  spots: months.asMap().entries
                      .map((e) => FlSpot(e.key.toDouble(), e.value.revenue / 100000))
                      .toList(),
                  isCurved: true,
                  color: AppColors.accentGreen,
                  barWidth: 2.5,
                  dotData: FlDotData(show: true),
                  belowBarData: BarAreaData(show: true, color: AppColors.accentGreen.withOpacity(0.08)),
                ),
                LineChartBarData(
                  spots: months.asMap().entries
                      .map((e) => FlSpot(e.key.toDouble(), e.value.expense / 100000))
                      .toList(),
                  isCurved: true,
                  color: AppColors.error,
                  barWidth: 2.5,
                  dotData: FlDotData(show: true),
                  belowBarData: BarAreaData(show: true, color: AppColors.error.withOpacity(0.08)),
                ),
              ],
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 34,
                    getTitlesWidget: (value, meta) => Text(
                      '${value.toStringAsFixed(0)}L',
                      style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                    ),
                  ),
                ),
                // ✅ FIX 1 continued: one label per aggregated month, skip non-integer x values
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= months.length || value != idx.toDouble()) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          months[idx].month,
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      );
                    },
                  ),
                ),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(color: AppColors.borderColor, strokeWidth: 1),
              ),
              borderData: FlBorderData(show: false),
            )),
          ),
        ]),
      ),
    );
  }

  Widget _buildVehicleIncomeChart(FleetDataService service) {
    final incomes = service.estimateVehicleIncomeLastMonths(3).entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final display = incomes.take(10).toList();
    final maxY = display.isEmpty ? 1.0 : display.first.value / 1000 + 10;
    return _ChartCard(
      title: 'Vehicle Income (Last 3 Months)',
      subtitle: 'Estimated income generated per vehicle',
      child: SizedBox(height: 280, child: BarChart(BarChartData(
        maxY: maxY,
        barGroups: display.asMap().entries.map((entry) {
          final idx = entry.key;
          final value = entry.value.value / 1000;
          return BarChartGroupData(x: idx, barRods: [BarChartRodData(toY: value, width: 18, borderRadius: BorderRadius.circular(6), color: AppColors.primary)]);
        }).toList(),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 34, getTitlesWidget: (v, meta) => Text('₹${v.toInt()}k', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)))),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, meta) {
            final idx = v.toInt();
            if (idx < 0 || idx >= display.length) return const SizedBox.shrink();
            return Padding(padding: const EdgeInsets.only(top: 6), child: Text(display[idx].key.replaceAll('KA', ''), style: const TextStyle(fontSize: 9, color: AppColors.textSecondary)));
          })),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (_) => FlLine(color: AppColors.borderColor, strokeWidth: 1)),
        borderData: FlBorderData(show: false),
      ))),
    );
  }

  Widget _buildOverspeedChart(FleetDataService service) {
    final overspeeds = service.overspeedCountsPerDriver().entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final display = overspeeds.take(8).toList();
    final maxY = display.isEmpty ? 1.0 : display.first.value.toDouble() + 2;
    return _ChartCard(
      title: 'Overspeed Violations (All Drivers)',
      subtitle: 'Latest counts from recorded violation data',
      child: SizedBox(height: 260, child: BarChart(BarChartData(
        maxY: maxY,
        barGroups: display.asMap().entries.map((entry) {
          final idx = entry.key;
          return BarChartGroupData(x: idx, barRods: [BarChartRodData(toY: entry.value.value.toDouble(), width: 18, borderRadius: BorderRadius.circular(6), color: AppColors.error)]);
        }).toList(),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 34, getTitlesWidget: (v, meta) => Text('${v.toInt()}', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)))),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, meta) {
            final idx = v.toInt();
            if (idx < 0 || idx >= display.length) return const SizedBox.shrink();
            return Padding(padding: const EdgeInsets.only(top: 6), child: Text(display[idx].key.split(' ').first, style: const TextStyle(fontSize: 9, color: AppColors.textSecondary)));
          })),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (_) => FlLine(color: AppColors.borderColor, strokeWidth: 1)),
        borderData: FlBorderData(show: false),
      ))),
    );
  }

  Widget _buildChargingSummaryCard(FleetDataService service) {
    final value = service.chargingExpenseLastMonths(3);
    return _ChartCard(
      title: 'Charging Expense (Last 3 Months)',
      subtitle: 'Estimated based on dataset revenue share',
      child: SizedBox(height: 140, child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('₹${value.toStringAsFixed(0)}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.accent)),
        const SizedBox(height: 8),
        const Text('Approximate charging cost over the last 3 months.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ])),
    );
  }

  Widget _buildCarCostBreakdownCard(FleetDataService service, String carNumber) {
    final costs = service.chargingAndMaintenanceForCar(carNumber);
    return _ChartCard(
      title: 'Car Cost Breakdown',
      subtitle: 'Charging vs maintenance for $carNumber',
      child: SizedBox(height: 170, child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
        _CostRow(label: 'Charging Cost', value: '₹${costs['charging']!.toStringAsFixed(1)}', color: AppColors.accent),
        const SizedBox(height: 12),
        _CostRow(label: 'Maintenance Cost', value: '₹${costs['maintenance']!.toStringAsFixed(1)}', color: AppColors.error),
        const SizedBox(height: 16),
        LinearProgressIndicator(value: costs['charging']! + costs['maintenance']! > 0 ? costs['charging']! / (costs['charging']! + costs['maintenance']!) : 0, minHeight: 10, backgroundColor: AppColors.borderColor, color: AppColors.accent),
      ])),
    );
  }
}

// ✅ Internal helper class for aggregated monthly data
class _AggregatedMonth {
  final String month;
  final double revenue;
  final double expense;
  const _AggregatedMonth({required this.month, required this.revenue, required this.expense});
}

class _CostRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _CostRow({required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
      ]);
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ]);
}

class _FinanceCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  const _FinanceCard({required this.title, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.borderColor)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        const SizedBox(height: 12),
        Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
      ]),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  const _ChartCard({required this.title, required this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.borderColor)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        const SizedBox(height: 18),
        child,
      ]),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.05, end: 0);
  }
}