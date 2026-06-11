import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';

class BrandsSection extends StatelessWidget {
  const BrandsSection({super.key});

  static const brands = [
    {'name': 'Tesla', 'icon': Icons.electric_car_rounded},
    {'name': 'BYD', 'icon': Icons.directions_car_rounded},
    {'name': 'Rivian', 'icon': Icons.electric_car_outlined},
    {'name': 'NIO', 'icon': Icons.car_repair_rounded},
    {'name': 'Lucid', 'icon': Icons.speed_rounded},
    {'name': 'Polestar', 'icon': Icons.star_rounded},
    {'name': 'Hyundai', 'icon': Icons.directions_car_filled_rounded},
    {'name': 'BMW iX', 'icon': Icons.electric_bolt_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Container(
      color: AppColors.sectionAlt,
      padding: EdgeInsets.symmetric(
        vertical: 48,
        horizontal: isMobile ? 24 : 80,
      ),
      child: Column(
        children: [
          const Text(
            'Compatible with leading EV manufacturers',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 13,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(duration: 600.ms),
          const SizedBox(height: 32),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: brands.asMap().entries.map((e) {
              return _BrandChip(
                name: e.value['name'] as String,
                icon: e.value['icon'] as IconData,
              ).animate().fadeIn(duration: 600.ms, delay: (e.key * 80).ms);
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _BrandChip extends StatefulWidget {
  final String name;
  final IconData icon;
  const _BrandChip({required this.name, required this.icon});

  @override
  State<_BrandChip> createState() => _BrandChipState();
}

class _BrandChipState extends State<_BrandChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: _hovered ? AppColors.primarySurface : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _hovered ? AppColors.primary.withOpacity(0.4) : AppColors.borderColor,
          ),
          boxShadow: _hovered
              ? [BoxShadow(color: AppColors.primary.withOpacity(0.1), blurRadius: 12, offset: const Offset(0, 4))]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(widget.icon, color: _hovered ? AppColors.primary : AppColors.textMuted, size: 18),
            const SizedBox(width: 8),
            Text(
              widget.name,
              style: TextStyle(
                color: _hovered ? AppColors.primary : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
