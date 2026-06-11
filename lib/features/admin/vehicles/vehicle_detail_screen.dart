import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/fleet_data_service.dart';

class VehicleDetailScreen extends StatelessWidget {
  final VehicleRecord vehicle;
  const VehicleDetailScreen({super.key, required this.vehicle});

  Color get _statusColor => switch (vehicle.status) {
    VehicleStatus.working => AppColors.accentGreen,
    VehicleStatus.garage => const Color(0xFFFF9800),
    VehicleStatus.charging => AppColors.accent,
  };

  String get _statusLabel => switch (vehicle.status) {
    VehicleStatus.working => 'Working',
    VehicleStatus.garage => 'In Garage',
    VehicleStatus.charging => 'Charging',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.sectionAlt,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(vehicle.carNumber, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        bottom: const PreferredSize(preferredSize: Size.fromHeight(1), child: Divider(height: 1, color: AppColors.borderColor)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Status banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.primary, AppColors.accent], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(children: [
              Container(width: 56, height: 56, decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(14)),
                  child: const Icon(Icons.directions_car_rounded, color: Colors.white, size: 30)),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(vehicle.carNumber, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
                Text('${vehicle.company} · ${vehicle.model}', style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.85))),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                child: Row(children: [
                  Container(width: 8, height: 8, decoration: BoxDecoration(color: _statusColor, shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                  Text(_statusLabel, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                ]),
              ),
            ]),
          ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.05),

          const SizedBox(height: 20),

          LayoutBuilder(builder: (context, c) {
            final isWide = c.maxWidth > 650;
            final cards = [
              _buildVehicleDetails(),
              _buildBatteryInfo(),
              _buildDriverInfo(),
              _buildFinancialInfo(),
            ];
            if (isWide) {
              return Column(children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: cards[0]), const SizedBox(width: 16), Expanded(child: cards[1])]),
                const SizedBox(height: 16),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: cards[2]), const SizedBox(width: 16), Expanded(child: cards[3])]),
              ]);
            }
            return Column(children: cards.expand((w) => [w, const SizedBox(height: 16)]).toList());
          }),
        ]),
      ),
    );
  }

  Widget _buildVehicleDetails() => _DetailCard(
    title: 'Vehicle Details',
    icon: Icons.directions_car_rounded,
    iconColor: AppColors.primary,
    rows: [
      ('Car Number', vehicle.carNumber),
      ('Company', vehicle.company),
      ('Model', vehicle.model),
      ('Motor Power', '${vehicle.motorPowerKw} kW'),
      ('Weight', '${vehicle.weightKg} kg'),
    ],
  );

  Widget _buildBatteryInfo() => _DetailCard(
    title: 'Battery Information',
    icon: Icons.battery_charging_full_rounded,
    iconColor: AppColors.accentGreen,
    customContent: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _DetailRow('Capacity', '${vehicle.batteryCapacityKwh} kWh'),
      const SizedBox(height: 8),
      _DetailRow('Predicted Range', '${vehicle.predictedRange.toStringAsFixed(0)} km'),
      const SizedBox(height: 12),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('Charge Level', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        Text('${vehicle.batteryPercentage}%', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
            color: vehicle.batteryPercentage > 50 ? AppColors.accentGreen : vehicle.batteryPercentage > 20 ? const Color(0xFFFF9800) : AppColors.error)),
      ]),
      const SizedBox(height: 8),
      ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: LinearProgressIndicator(
          value: vehicle.batteryPercentage / 100,
          minHeight: 10,
          backgroundColor: AppColors.borderColor,
          color: vehicle.batteryPercentage > 50 ? AppColors.accentGreen : vehicle.batteryPercentage > 20 ? const Color(0xFFFF9800) : AppColors.error,
        ),
      ),
    ]),
  );

  Widget _buildDriverInfo() => _DetailCard(
    title: 'Driver Information',
    icon: Icons.badge_rounded,
    iconColor: AppColors.accent,
    rows: [
      ('Driver ID', vehicle.driverId),
      ('Driver Name', vehicle.driverName),
      ('Company', vehicle.company),
    ],
  );

  Widget _buildFinancialInfo() => _DetailCard(
    title: 'Financial Summary',
    icon: Icons.account_balance_wallet_rounded,
    iconColor: vehicle.profit >= 0 ? AppColors.accentGreen : AppColors.error,
    customContent: Column(children: [
      _FinRow('Total Income', '₹${vehicle.totalIncome.toStringAsFixed(0)}', AppColors.accentGreen),
      const SizedBox(height: 8),
      _FinRow('Total Expense', '₹${vehicle.totalExpense.toStringAsFixed(0)}', AppColors.error),
      const Divider(color: AppColors.borderColor, height: 20),
      _FinRow('Net Profit/Loss', '₹${vehicle.profit.toStringAsFixed(0)}',
          vehicle.profit >= 0 ? AppColors.accentGreen : AppColors.error, bold: true),
    ]),
  );
}

class _DetailCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final List<(String, String)>? rows;
  final Widget? customContent;
  const _DetailCard({required this.title, required this.icon, required this.iconColor, this.rows, this.customContent});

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
        Row(children: [
          Container(width: 32, height: 32, decoration: BoxDecoration(color: iconColor.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: iconColor, size: 16)),
          const SizedBox(width: 10),
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        ]),
        const SizedBox(height: 16),
        if (customContent != null) customContent!
        else Column(children: rows!.map((r) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _DetailRow(r.$1, r.$2),
        )).toList()),
      ]),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.03);
  }
}

class _DetailRow extends StatelessWidget {
  final String label, value;
  const _DetailRow(this.label, this.value);
  @override
  Widget build(BuildContext context) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
    Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
    Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
  ]);
}

class _FinRow extends StatelessWidget {
  final String label, value;
  final Color color;
  final bool bold;
  const _FinRow(this.label, this.value, this.color, {this.bold = false});
  @override
  Widget build(BuildContext context) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
    Text(label, style: TextStyle(fontSize: 13, color: bold ? AppColors.textPrimary : AppColors.textSecondary, fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
    Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
  ]);
}
