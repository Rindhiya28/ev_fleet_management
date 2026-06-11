import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/fleet_data_service.dart';

class ChargingManagementScreen extends StatelessWidget {
  const ChargingManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FleetDataService.instance;
    final activeCount = service.chargingRecords.where((r) => r.isCharging).length;
    final inactiveCount = service.chargingRecords.where((r) => !r.isCharging).length;

    return Scaffold(
      backgroundColor: AppColors.sectionAlt,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _buildHeader(),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: _ChargingCard(title: 'Vehicles Charging', value: '$activeCount', color: AppColors.accent)),
            const SizedBox(width: 16),
            Expanded(child: _ChargingCard(title: 'Not Charging', value: '$inactiveCount', color: const Color(0xFFFF9800))),
            const SizedBox(width: 16),
            Expanded(child: _ChargingCard(title: 'Total Expense', value: '₹${service.totalChargingExpense.toStringAsFixed(0)}', color: AppColors.error)),
          ]),
          const SizedBox(height: 24),
          Expanded(child: _buildTable(service.chargingRecords)),
        ]),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
      Text('Charging Management', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
      SizedBox(height: 4),
      Text('Monitor charging activity, costs, and charging status.', style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
    ]).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildTable(List<ChargingRecord> records) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.borderColor)),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: const BoxDecoration(color: AppColors.sectionAlt, borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
          child: const Row(children: [
            Expanded(flex: 3, child: Text('Vehicle', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary))),
            Expanded(flex: 3, child: Text('Driver', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary))),
            Expanded(flex: 2, child: Text('Status', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary))),
            Expanded(flex: 2, child: Text('Expense', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary))),
          ]),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: records.length,
            separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.borderColor),
            itemBuilder: (context, i) => _ChargingRow(record: records[i], index: i),
          ),
        ),
      ]),
    ).animate().fadeIn(duration: 500.ms);
  }
}

class _ChargingCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  const _ChargingCard({required this.title, required this.value, required this.color});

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

class _ChargingRow extends StatefulWidget {
  final ChargingRecord record;
  final int index;
  const _ChargingRow({required this.record, required this.index});

  @override
  State<_ChargingRow> createState() => _ChargingRowState();
}

class _ChargingRowState extends State<_ChargingRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        color: _hovered ? AppColors.primarySurface : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(children: [
          Expanded(flex: 3, child: Text(widget.record.carNumber, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600))),
          Expanded(flex: 3, child: Text(widget.record.driverName, style: const TextStyle(color: AppColors.textSecondary))),
          Expanded(flex: 2, child: Text(widget.record.isCharging ? 'Charging' : 'Idle', style: TextStyle(color: widget.record.isCharging ? AppColors.accentGreen : AppColors.textSecondary))),
          Expanded(flex: 2, child: Text('₹${widget.record.chargingExpense.toStringAsFixed(1)}', style: const TextStyle(color: AppColors.textPrimary))),
        ]),
      ),
    ).animate(delay: Duration(milliseconds: widget.index * 40)).fadeIn().slideX(begin: 0.02, end: 0);
  }
}
