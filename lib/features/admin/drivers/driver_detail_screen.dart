import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/fleet_data_service.dart';

class DriverDetailScreen extends StatelessWidget {
  final DriverRecord driver;
  const DriverDetailScreen({super.key, required this.driver});

  @override
  Widget build(BuildContext context) {
    final history = [
      driver.totalRevenue * 0.22,
      driver.totalRevenue * 0.28,
      driver.totalRevenue * 0.24,
      driver.totalRevenue * 0.26,
    ];
    return Scaffold(
      backgroundColor: AppColors.sectionAlt,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(driver.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _buildProfileCard(),
          const SizedBox(height: 20),
          _buildInfoRow('Vehicle', driver.carNumber),
          _buildInfoRow('Company', driver.company),
          _buildInfoRow('Trips', driver.totalTrips.toString()),
          _buildInfoRow('Distance', '${driver.totalDistance.toStringAsFixed(0)} km'),
          _buildInfoRow('Overspeed Events', driver.overspeedCount.toString()),
          _buildInfoRow('Penalty Count', driver.penaltyCount.toString()),
          const SizedBox(height: 24),
          _buildSectionTitle('Revenue History'),
          _buildRevenueHistory(history),
          const SizedBox(height: 24),
          _buildSectionTitle('Penalty Summary'),
          _buildPenaltySummary(),
        ]),
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Row(children: [
        CircleAvatar(radius: 30, backgroundColor: AppColors.primarySurface, child: const Icon(Icons.person_rounded, color: AppColors.primary, size: 32)),
        const SizedBox(width: 18),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(driver.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          const SizedBox(height: 6),
          Text(driver.company, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 14),
          Row(children: [
            _pill('Revenue', '₹${driver.totalRevenue.toStringAsFixed(0)}', AppColors.accentGreen),
            const SizedBox(width: 10),
            _pill('Profit', '₹${driver.profit.toStringAsFixed(0)}', AppColors.accent),
          ]),
        ])),
      ]),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
      ]),
    );
  }

  Widget _buildSectionTitle(String text) {
    return Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary));
  }

  Widget _buildRevenueHistory(List<double> history) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.borderColor)),
      child: Column(children: history.asMap().entries.map((entry) {
        final idx = entry.key;
        final value = entry.value;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(['Dec', 'Jan', 'Feb', 'Mar'][idx], style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            Text('₹${(value / 1000).toStringAsFixed(1)}k', style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
          ]),
        );
      }).toList()),
    );
  }

  Widget _buildPenaltySummary() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.borderColor)),
      child: Column(children: [
        _buildInfoRow('Total Penalties', driver.penaltyCount.toString()),
        _buildInfoRow('Overspeed Count', driver.overspeedCount.toString()),
        _buildInfoRow('Estimated Fine', '₹${(driver.penaltyCount * 250).toStringAsFixed(0)}'),
      ]),
    );
  }

  Widget _pill(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}
