import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/fleet_data_service.dart';
import 'vehicle_detail_screen.dart';

class VehicleManagementScreen extends StatefulWidget {
  const VehicleManagementScreen({super.key});
  @override
  State<VehicleManagementScreen> createState() => _VehicleManagementScreenState();
}

class _VehicleManagementScreenState extends State<VehicleManagementScreen> {
  String _search = '';
  VehicleStatus? _filterStatus;
  String _sortBy = 'battery'; // battery | revenue

  List<VehicleRecord> get _filtered {
    var list = FleetDataService.instance.vehicles.where((v) {
      final matchSearch = _search.isEmpty ||
          v.carNumber.toLowerCase().contains(_search.toLowerCase()) ||
          v.driverName.toLowerCase().contains(_search.toLowerCase()) ||
          v.model.toLowerCase().contains(_search.toLowerCase());
      final matchStatus = _filterStatus == null || v.status == _filterStatus;
      return matchSearch && matchStatus;
    }).toList();

    if (_sortBy == 'battery') {
      list.sort((a, b) => b.batteryPercentage.compareTo(a.batteryPercentage));
    } else {
      list.sort((a, b) => b.totalIncome.compareTo(a.totalIncome));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.sectionAlt,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _buildHeader(),
          const SizedBox(height: 20),
          _buildFilters(),
          const SizedBox(height: 16),
          Expanded(child: _buildTable()),
        ]),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
        Text('Vehicle Management', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
        SizedBox(height: 4),
        Text('Monitor and manage all fleet vehicles', style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
      ])),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(20)),
        child: Text('${FleetDataService.instance.totalVehicles} Vehicles',
            style: const TextStyle(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w600)),
      ),
    ]).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildFilters() {
    return Row(children: [
      Expanded(
        child: TextField(
          onChanged: (v) => setState(() => _search = v),
          decoration: InputDecoration(
            hintText: 'Search by car number, driver or model...',
            hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
            prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 20),
            filled: true, fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.borderColor)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.borderColor)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ),
      const SizedBox(width: 12),
      _FilterChip(label: 'All', selected: _filterStatus == null, onTap: () => setState(() => _filterStatus = null)),
      const SizedBox(width: 8),
      _FilterChip(label: 'Working', selected: _filterStatus == VehicleStatus.working, color: AppColors.accentGreen, onTap: () => setState(() => _filterStatus = VehicleStatus.working)),
      const SizedBox(width: 8),
      _FilterChip(label: 'Garage', selected: _filterStatus == VehicleStatus.garage, color: const Color(0xFFFF9800), onTap: () => setState(() => _filterStatus = VehicleStatus.garage)),
      const SizedBox(width: 8),
      _FilterChip(label: 'Charging', selected: _filterStatus == VehicleStatus.charging, color: AppColors.accent, onTap: () => setState(() => _filterStatus = VehicleStatus.charging)),
      const SizedBox(width: 12),
      PopupMenuButton<String>(
        onSelected: (v) => setState(() => _sortBy = v),
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'battery', child: Text('Sort: Battery %')),
          PopupMenuItem(value: 'revenue', child: Text('Sort: Revenue')),
        ],
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.borderColor)),
          child: const Row(children: [
            Icon(Icons.sort_rounded, size: 16, color: AppColors.textSecondary),
            SizedBox(width: 6),
            Text('Sort', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          ]),
        ),
      ),
    ]);
  }

  Widget _buildTable() {
    final vehicles = _filtered;
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.borderColor),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))]),
      child: Column(children: [
        // Header row
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(color: AppColors.sectionAlt, borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
          child: const Row(children: [
            Expanded(flex: 2, child: Text('Car Number', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary))),
            Expanded(flex: 2, child: Text('Company / Model', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary))),
            Expanded(flex: 2, child: Text('Driver', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary))),
            Expanded(flex: 1, child: Text('Battery', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary))),
            Expanded(flex: 2, child: Text('Status', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary))),
            SizedBox(width: 40),
          ]),
        ),
        Expanded(
          child: vehicles.isEmpty
              ? const Center(child: Text('No vehicles match the filter', style: TextStyle(color: AppColors.textMuted)))
              : ListView.separated(
                  itemCount: vehicles.length,
                  separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.borderColor),
                  itemBuilder: (context, i) => _VehicleRow(vehicle: vehicles[i], index: i,
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => VehicleDetailScreen(vehicle: vehicles[i])))),
                ),
        ),
      ]),
    ).animate().fadeIn(duration: 500.ms);
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  const _FilterChip({required this.label, required this.selected, this.color = AppColors.primary, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.12) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? color : AppColors.borderColor, width: selected ? 1.5 : 1),
        ),
        child: Text(label, style: TextStyle(fontSize: 13, fontWeight: selected ? FontWeight.w600 : FontWeight.w400, color: selected ? color : AppColors.textSecondary)),
      ),
    );
  }
}

class _VehicleRow extends StatefulWidget {
  final VehicleRecord vehicle;
  final int index;
  final VoidCallback onTap;
  const _VehicleRow({required this.vehicle, required this.index, required this.onTap});

  @override
  State<_VehicleRow> createState() => _VehicleRowState();
}

class _VehicleRowState extends State<_VehicleRow> {
  bool _hovered = false;

  Color get _statusColor => switch (widget.vehicle.status) {
    VehicleStatus.working => AppColors.accentGreen,
    VehicleStatus.garage => const Color(0xFFFF9800),
    VehicleStatus.charging => AppColors.accent,
  };

  String get _statusLabel => switch (widget.vehicle.status) {
    VehicleStatus.working => 'Working',
    VehicleStatus.garage => 'Garage',
    VehicleStatus.charging => 'Charging',
  };

  @override
  Widget build(BuildContext context) {
    final v = widget.vehicle;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          color: _hovered ? AppColors.primarySurface : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [
            Expanded(flex: 2, child: Text(v.carNumber, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
            Expanded(flex: 2, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(v.company, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
              Text(v.model, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
            ])),
            Expanded(flex: 2, child: Text(v.driverName, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary))),
            Expanded(flex: 1, child: Row(children: [
              Container(
                width: 36, height: 6,
                decoration: BoxDecoration(color: AppColors.borderColor, borderRadius: BorderRadius.circular(3)),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: v.batteryPercentage / 100,
                  child: Container(decoration: BoxDecoration(
                    color: v.batteryPercentage > 50 ? AppColors.accentGreen : v.batteryPercentage > 20 ? const Color(0xFFFF9800) : AppColors.error,
                    borderRadius: BorderRadius.circular(3),
                  )),
                ),
              ),
              const SizedBox(width: 6),
              Text('${v.batteryPercentage}%', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ])),
            Expanded(flex: 2, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: _statusColor.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 6, height: 6, decoration: BoxDecoration(color: _statusColor, shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Text(_statusLabel, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _statusColor)),
              ]),
            )),
            SizedBox(width: 40, child: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: _hovered ? AppColors.primary : AppColors.textMuted)),
          ]),
        ),
      ),
    ).animate(delay: Duration(milliseconds: widget.index * 40)).fadeIn().slideX(begin: 0.02, end: 0);
  }
}
