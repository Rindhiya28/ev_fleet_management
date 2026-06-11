import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/fleet_data_service.dart';
import 'driver_detail_screen.dart';

class DriverManagementScreen extends StatelessWidget {
  const DriverManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final drivers = FleetDataService.instance.drivers;
    return Scaffold(
      backgroundColor: AppColors.sectionAlt,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _buildHeader(),
          const SizedBox(height: 20),
          _buildSummaryCards(context),
          const SizedBox(height: 24),
          Expanded(child: _buildDriverTable(context, drivers)),
        ]),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
      Text('Driver Management', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
      SizedBox(height: 4),
      Text('View driver performance, revenue, and safety metrics.', style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
    ]).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildSummaryCards(BuildContext context) {
    final drivers = FleetDataService.instance.drivers;
    final totalRevenue = drivers.fold<double>(0, (sum, item) => sum + item.totalRevenue);
    final totalProfit = drivers.fold<double>(0, (sum, item) => sum + item.profit);
    return Row(children: [
      Expanded(child: _SummaryCard(title: 'Total Drivers', value: '${drivers.length}', color: AppColors.primary, icon: Icons.badge_rounded)),
      const SizedBox(width: 16),
      Expanded(child: _SummaryCard(title: 'Total Revenue', value: '₹${(totalRevenue / 100000).toStringAsFixed(1)}L', color: AppColors.accentGreen, icon: Icons.trending_up_rounded)),
      const SizedBox(width: 16),
      Expanded(child: _SummaryCard(title: 'Total Profit', value: '₹${(totalProfit / 100000).toStringAsFixed(1)}L', color: AppColors.accent, icon: Icons.account_balance_wallet_rounded)),
    ]);
  }

  Widget _buildDriverTable(BuildContext context, List<DriverRecord> drivers) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            color: AppColors.sectionAlt,
          ),
          child: const Row(children: [
            Expanded(flex: 3, child: Text('Driver Name', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary))),
            Expanded(flex: 2, child: Text('Vehicle', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary))),
            Expanded(flex: 2, child: Text('Revenue', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary))),
            Expanded(flex: 2, child: Text('Profit', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary))),
            Expanded(flex: 1, child: Text('Overspeed', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary))),
            SizedBox(width: 40),
          ]),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: drivers.length,
            separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.borderColor),
            itemBuilder: (context, i) {
              final driver = drivers[i];
              return _DriverRow(driver: driver, index: i, onTap: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => DriverDetailScreen(driver: driver)));
              });
            },
          ),
        ),
      ]),
    ).animate().fadeIn(duration: 500.ms);
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;
  const _SummaryCard({required this.title, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Row(children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ])),
      ]),
    );
  }
}

class _DriverRow extends StatefulWidget {
  final DriverRecord driver;
  final int index;
  final VoidCallback onTap;
  const _DriverRow({required this.driver, required this.index, required this.onTap});

  @override
  State<_DriverRow> createState() => _DriverRowState();
}

class _DriverRowState extends State<_DriverRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          color: _hovered ? AppColors.primarySurface : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(children: [
            Expanded(flex: 3, child: Text(widget.driver.name, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
            Expanded(flex: 2, child: Text(widget.driver.carNumber, style: const TextStyle(color: AppColors.textSecondary))),
            Expanded(flex: 2, child: Text('₹${widget.driver.totalRevenue.toStringAsFixed(0)}', style: const TextStyle(color: AppColors.textPrimary))),
            Expanded(flex: 2, child: Text('₹${widget.driver.profit.toStringAsFixed(0)}', style: const TextStyle(color: AppColors.accent))),
            Expanded(flex: 1, child: Text('${widget.driver.overspeedCount}', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textPrimary))),
            const SizedBox(width: 40, child: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textMuted)),
          ]),
        ),
      ),
    ).animate(delay: Duration(milliseconds: widget.index * 40)).fadeIn().slideX(begin: 0.02, end: 0);
  }
}
