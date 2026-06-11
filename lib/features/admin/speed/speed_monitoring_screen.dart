import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/fleet_data_service.dart';

class SpeedMonitoringScreen extends StatelessWidget {
  const SpeedMonitoringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FleetDataService.instance;

    // ✅ FIX: Derive top penalized driver by overspeedCount (matches the chart),
    //         not by penalty rupee amount (which was returning Nisha Rani instead of Naveen).
    final sortedByViolations = [...service.speedRecords]
      ..sort((a, b) => b.overspeedCount.compareTo(a.overspeedCount));
    final topViolator = sortedByViolations.isNotEmpty
        ? sortedByViolations.first.driverName
        : '—';

    return Scaffold(
      backgroundColor: AppColors.sectionAlt,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _buildHeader(),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: _StatCard(title: 'Total Violations', value: '${service.totalViolations}', icon: Icons.gavel_rounded, color: AppColors.error)),
            const SizedBox(width: 16),
            // ✅ FIX: Use topViolator (by overspeedCount) instead of service.mostPenalizedDriver (by penalty ₹)
            Expanded(child: _StatCard(title: 'Top Penalized', value: topViolator, icon: Icons.person_rounded, color: AppColors.accent)),
            const SizedBox(width: 16),
            Expanded(child: _StatCard(title: 'Total Penalty', value: '₹${service.totalPenaltyAmount.toStringAsFixed(0)}', icon: Icons.warning_rounded, color: AppColors.primary)),
          ]),
          const SizedBox(height: 24),
          Expanded(child: _buildContent(service)),
        ]),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
      Text('Speed Monitoring', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
      SizedBox(height: 4),
      Text('Watch overspeed events and driver safety metrics.', style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
    ]).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildContent(FleetDataService service) {
    final allRecords = [...service.speedRecords]..sort((a, b) => b.overspeedCount.compareTo(a.overspeedCount));
    final records = allRecords.take(25).toList();
    final maxY = records.isEmpty ? 1.0 : records.first.overspeedCount.toDouble() + 2.0;
    return Column(children: [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.borderColor)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Driver vs Overspeed Count', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          SizedBox(height: 260, child: BarChart(BarChartData(
            maxY: maxY,
            barGroups: records.asMap().entries.map((entry) {
              final idx = entry.key;
              return BarChartGroupData(x: idx, barRods: [BarChartRodData(toY: entry.value.overspeedCount.toDouble(), color: AppColors.error, width: 14, borderRadius: BorderRadius.circular(6))]);
            }).toList(),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32, getTitlesWidget: (value, meta) => Text(value.toInt().toString(), style: const TextStyle(fontSize: 10, color: AppColors.textMuted)))),
              bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 56, getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= records.length) return const SizedBox.shrink();
                final driver = records[idx].driverName;
                final parts = driver.split(' ');
                final firstName = parts.isNotEmpty ? parts.first : driver;
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(firstName, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                );
              })),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (_) => FlLine(color: AppColors.borderColor, strokeWidth: 1)),
            borderData: FlBorderData(show: false),
            barTouchData: BarTouchData(enabled: true, touchTooltipData: BarTouchTooltipData(getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final driver = records[group.x.toInt()].driverName;
              return BarTooltipItem('$driver\n${rod.toY.toInt()} violations', const TextStyle(color: Colors.white, fontSize: 11));
            })),
          ))),
        ]),
      ),
      const SizedBox(height: 24),
      Expanded(child: _buildTable(allRecords)),
    ]);
  }

  Widget _buildTable(List<SpeedRecord> records) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.borderColor)),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: const BoxDecoration(color: AppColors.sectionAlt, borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
          child: const Row(children: [
            Expanded(flex: 3, child: Text('Driver', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary))),
            Expanded(flex: 2, child: Text('Vehicle', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary))),
            Expanded(flex: 2, child: Text('Current Speed', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary))),
            Expanded(flex: 2, child: Text('Penalty', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary))),
          ]),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: records.length,
            separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.borderColor),
            itemBuilder: (context, i) {
              final record = records[i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(children: [
                  Expanded(flex: 3, child: Text(record.driverName, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600))),
                  Expanded(flex: 2, child: Text(record.carNumber, style: const TextStyle(color: AppColors.textSecondary))),
                  Expanded(flex: 2, child: Text('${record.maxSpeed.toStringAsFixed(1)} km/h', style: const TextStyle(color: AppColors.textPrimary))),
                  Expanded(flex: 2, child: Text('₹${record.totalPenaltyAmount.toStringAsFixed(0)}', style: const TextStyle(color: AppColors.error))),
                ]),
              );
            },
          ),
        ),
      ]),
    ).animate().fadeIn(duration: 500.ms);
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.borderColor)),
      child: Row(children: [
        Container(width: 42, height: 42, decoration: BoxDecoration(color: color.withAlpha((0.12 * 255).round()), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size: 22)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ])),
      ]),
    );
  }
}