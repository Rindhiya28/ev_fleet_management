import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../../../core/theme/app_colors.dart';

class FeaturesSection extends StatefulWidget {
  const FeaturesSection({super.key});

  @override
  State<FeaturesSection> createState() => _FeaturesSectionState();
}

class _FeaturesSectionState extends State<FeaturesSection> {
  bool _visible = false;

  static const features = [
    {
      'icon': Icons.location_on_rounded,
      'title': 'Real-Time Tracking',
      'description': 'Monitor exact vehicle location, speed, and movement patterns with live GPS tracking and geofencing alerts.',
      'color': AppColors.primary,
      'tag': 'Live',
    },
    {
      'icon': Icons.battery_charging_full_rounded,
      'title': 'Battery Health Monitor',
      'description': 'Track battery state of health, capacity degradation, and get predictive alerts before critical failures.',
      'color': AppColors.accentGreen,
      'tag': 'AI-Powered',
    },
    {
      'icon': Icons.route_rounded,
      'title': 'Route Optimization',
      'description': 'AI-driven route planning that accounts for battery range, charging station locations, and traffic conditions.',
      'color': AppColors.accent,
      'tag': 'Smart',
    },
    {
      'icon': Icons.speed_rounded,
      'title': 'Driver Behavior Analytics',
      'description': 'Analyze acceleration, braking, and speed patterns to reduce energy consumption and improve safety scores.',
      'color': Color(0xFF7C3AED),
      'tag': 'Analytics',
    },
    {
      'icon': Icons.build_rounded,
      'title': 'Predictive Maintenance',
      'description': 'Machine learning models predict maintenance needs before breakdowns occur, minimizing downtime.',
      'color': AppColors.accentOrange,
      'tag': 'ML',
    },
    {
      'icon': Icons.bar_chart_rounded,
      'title': 'Cost & Energy Reports',
      'description': 'Comprehensive dashboards showing energy costs, consumption patterns, and ROI analysis.',
      'color': Color(0xFF059669),
      'tag': 'Reports',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return VisibilityDetector(
      key: const Key('features-section'),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.1 && !_visible) {
          setState(() => _visible = true);
        }
      },
      child: Container(
        color: Colors.white,
        padding: EdgeInsets.symmetric(vertical: 100, horizontal: isMobile ? 24 : 80),
        child: Column(
          children: [
            _buildSectionHeader(),
            const SizedBox(height: 64),
            _buildFeaturesGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.primarySurface,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: AppColors.primary.withOpacity(0.25)),
          ),
          child: const Text(
            'POWERFUL FEATURES',
            style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 2),
          ),
        ).animate(target: _visible ? 1 : 0).fadeIn(duration: 600.ms),
        const SizedBox(height: 20),
        const Text(
          'Everything you need to\nmanage your EV fleet',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 42,
            fontWeight: FontWeight.w800,
            height: 1.2,
            letterSpacing: -1,
          ),
          textAlign: TextAlign.center,
        ).animate(target: _visible ? 1 : 0).fadeIn(duration: 600.ms, delay: 200.ms).slideY(begin: 0.3, end: 0),
        const SizedBox(height: 16),
        const Text(
          'Built for fleet managers who demand real-time insights,\npredictive intelligence, and seamless operations.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 16, height: 1.6),
          textAlign: TextAlign.center,
        ).animate(target: _visible ? 1 : 0).fadeIn(duration: 600.ms, delay: 300.ms),
      ],
    );
  }

  Widget _buildFeaturesGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = constraints.maxWidth > 900 ? 3 : constraints.maxWidth > 600 ? 2 : 1;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: count,
            mainAxisSpacing: 20,
            crossAxisSpacing: 20,
            childAspectRatio: 1.15,
          ),
          itemCount: features.length,
          itemBuilder: (context, index) {
            return FeatureCard(feature: features[index], delay: index * 100, visible: _visible);
          },
        );
      },
    );
  }
}

class FeatureCard extends StatefulWidget {
  final Map<String, dynamic> feature;
  final int delay;
  final bool visible;
  const FeatureCard({super.key, required this.feature, required this.delay, required this.visible});

  @override
  State<FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<FeatureCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.feature['color'] as Color;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: _hovered ? color.withOpacity(0.04) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _hovered ? color.withOpacity(0.3) : AppColors.borderColor),
          boxShadow: _hovered
              ? [BoxShadow(color: color.withOpacity(0.12), blurRadius: 24, offset: const Offset(0, 8))]
              : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(widget.feature['icon'] as IconData, color: color, size: 26),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    widget.feature['tag'] as String,
                    style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              widget.feature['title'] as String,
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Text(
              widget.feature['description'] as String,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13.5, height: 1.6),
            ),
            const Spacer(),
            AnimatedOpacity(
              opacity: _hovered ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: Row(
                children: [
                  Text('Learn more', style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_forward_rounded, color: color, size: 14),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate(target: widget.visible ? 1 : 0)
        .fadeIn(duration: 600.ms, delay: widget.delay.ms)
        .slideY(begin: 0.3, end: 0);
  }
}
