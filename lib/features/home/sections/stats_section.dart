import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../../../core/theme/app_colors.dart';

class StatsSection extends StatefulWidget {
  const StatsSection({super.key});

  @override
  State<StatsSection> createState() => _StatsSectionState();
}

class _StatsSectionState extends State<StatsSection> {
  bool _visible = false;

  static const stats = [
    {'value': '500+', 'label': 'Enterprise Fleets', 'desc': 'Across 42 countries', 'icon': Icons.business_rounded, 'color': AppColors.primary},
    {'value': '10K+', 'label': 'EVs Managed', 'desc': 'And growing daily', 'icon': Icons.electric_car_rounded, 'color': AppColors.accentGreen},
    {'value': '35%', 'label': 'Cost Reduction', 'desc': 'Average savings', 'icon': Icons.trending_down_rounded, 'color': AppColors.accent},
    {'value': '99.9%', 'label': 'System Uptime', 'desc': 'SLA guaranteed', 'icon': Icons.verified_rounded, 'color': Color(0xFF7C3AED)},
  ];

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return VisibilityDetector(
      key: const Key('stats-section'),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.1 && !_visible) setState(() => _visible = true);
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 80, horizontal: isMobile ? 24 : 80),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A6BFF), Color(0xFF0891B2)],
          ),
        ),
        child: Column(
          children: [
            const Text(
              'Trusted by world\'s leading fleets',
              style: TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w800, letterSpacing: -0.5),
              textAlign: TextAlign.center,
            ).animate(target: _visible ? 1 : 0).fadeIn(duration: 600.ms),
            const SizedBox(height: 12),
            const Text(
              'Our numbers speak for themselves',
              style: TextStyle(color: Colors.white70, fontSize: 16),
              textAlign: TextAlign.center,
            ).animate(target: _visible ? 1 : 0).fadeIn(duration: 600.ms, delay: 200.ms),
            const SizedBox(height: 60),
            LayoutBuilder(
              builder: (context, constraints) {
                final count = constraints.maxWidth > 800 ? 4 : constraints.maxWidth > 500 ? 2 : 1;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: count,
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 20,
                    childAspectRatio: 1.4,
                  ),
                  itemCount: stats.length,
                  itemBuilder: (context, i) {
                    final s = stats[i];
                    return _StatCard(
                      value: s['value'] as String,
                      label: s['label'] as String,
                      desc: s['desc'] as String,
                      icon: s['icon'] as IconData,
                      delay: i * 100,
                      visible: _visible,
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatefulWidget {
  final String value, label, desc;
  final IconData icon;
  final int delay;
  final bool visible;
  const _StatCard({required this.value, required this.label, required this.desc, required this.icon, required this.delay, required this.visible});

  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: _hovered ? Colors.white.withOpacity(0.2) : Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(widget.icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 16),
            Text(
              widget.value,
              style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w900, letterSpacing: -1),
            ),
            const SizedBox(height: 4),
            Text(widget.label, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
            Text(widget.desc, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
          ],
        ),
      ),
    ).animate(target: widget.visible ? 1 : 0)
        .fadeIn(duration: 600.ms, delay: widget.delay.ms)
        .slideY(begin: 0.3, end: 0);
  }
}
