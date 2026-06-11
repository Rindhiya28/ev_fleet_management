import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../../../core/theme/app_colors.dart';

class AboutSection extends StatefulWidget {
  const AboutSection({super.key});

  @override
  State<AboutSection> createState() => _AboutSectionState();
}

class _AboutSectionState extends State<AboutSection> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return VisibilityDetector(
      key: const Key('about-section'),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.1 && !_visible) setState(() => _visible = true);
      },
      child: Container(
        color: AppColors.sectionAlt,
        padding: EdgeInsets.symmetric(vertical: 100, horizontal: isMobile ? 24 : 80),
        child: isMobile ? _buildMobileLayout() : _buildDesktopLayout(),
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(flex: 5, child: _buildVisualPanel()),
        const SizedBox(width: 80),
        Expanded(flex: 5, child: _buildContent()),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      children: [
        _buildContent(),
        const SizedBox(height: 48),
        _buildVisualPanel(),
      ],
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.accentGreen.withOpacity(0.1),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: AppColors.accentGreen.withOpacity(0.3)),
          ),
          child: const Text('ABOUT EVFLEET PRO',
              style: TextStyle(color: AppColors.accentGreen, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 2)),
        ).animate(target: _visible ? 1 : 0).fadeIn(duration: 600.ms),
        const SizedBox(height: 20),
        const Text(
          'Redefining how businesses\nmanage electric fleets',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 38, fontWeight: FontWeight.w800, height: 1.2, letterSpacing: -0.5),
        ).animate(target: _visible ? 1 : 0).fadeIn(duration: 600.ms, delay: 150.ms).slideX(begin: 0.3, end: 0),
        const SizedBox(height: 20),
        const Text(
          'At EVFleet Pro, we\'re dedicated to transforming the way businesses manage their electric vehicle fleets. We understand the challenges fleet managers face — from range anxiety to maintenance complexity.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 15, height: 1.7),
        ).animate(target: _visible ? 1 : 0).fadeIn(duration: 600.ms, delay: 250.ms),
        const SizedBox(height: 16),
        const Text(
          'Our platform delivers real-time intelligence, predictive analytics, and automated workflows that reduce operational costs by up to 35% while maximizing fleet uptime.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 15, height: 1.7),
        ).animate(target: _visible ? 1 : 0).fadeIn(duration: 600.ms, delay: 300.ms),
        const SizedBox(height: 36),
        ...[
          'Real-time vehicle health monitoring',
          'AI-powered predictive maintenance',
          'Integrated charging station management',
          'Customizable alerts and notifications',
        ].asMap().entries.map((e) => _CheckItem(text: e.value, delay: 400 + e.key * 80, visible: _visible)),
        const SizedBox(height: 36),
        ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(100),
              side: const BorderSide(color: AppColors.primary),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text('Learn More About Us', style: TextStyle(fontWeight: FontWeight.w600)),
              SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, size: 16),
            ],
          ),
        ).animate(target: _visible ? 1 : 0).fadeIn(duration: 600.ms, delay: 700.ms),
      ],
    );
  }

  Widget _buildVisualPanel() {
    return Container(
      height: 480,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.borderColor),
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: AppColors.primary.withOpacity(0.08), blurRadius: 40, offset: const Offset(0, 16)),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.borderColor)),
            ),
            child: Row(
              children: [
                const Icon(Icons.electric_car_rounded, color: AppColors.primary, size: 20),
                const SizedBox(width: 10),
                const Text('Fleet Overview', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 14)),
                const Spacer(),
                _StatusDot(color: AppColors.accentGreen, label: '47 Online'),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Expanded(flex: 3, child: _buildMapPlaceholder()),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _MetricBox(label: 'Total Distance', value: '12,840 km', icon: Icons.route_rounded, color: AppColors.primary)),
                      const SizedBox(width: 12),
                      Expanded(child: _MetricBox(label: 'Energy Saved', value: '2.4 MWh', icon: Icons.bolt_rounded, color: AppColors.accentGreen)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _MetricBox(label: 'Cost Saved', value: '₹4,280', icon: Icons.savings_rounded, color: AppColors.accent)),
                      const SizedBox(width: 12),
                      Expanded(child: _MetricBox(label: 'CO₂ Reduced', value: '3.2 tons', icon: Icons.eco_rounded, color: const Color(0xFF059669))),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate(target: _visible ? 1 : 0).fadeIn(duration: 800.ms, delay: 200.ms).slideX(begin: -0.3, end: 0);
  }

  Widget _buildMapPlaceholder() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.sectionAlt,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _MapGridPainter())),
            Positioned(top: 50, left: 80, child: _MapPin(color: AppColors.accentGreen)),
            Positioned(top: 100, left: 160, child: _MapPin(color: AppColors.primary)),
            Positioned(top: 60, left: 240, child: _MapPin(color: AppColors.warning)),
            Positioned(top: 130, left: 120, child: _MapPin(color: AppColors.accentGreen)),
            Positioned(
              bottom: 12, right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.borderColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.map_rounded, color: AppColors.textMuted, size: 12),
                    SizedBox(width: 4),
                    Text('Live Fleet Map', style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  final Color color;
  const _MapPin({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: color.withOpacity(0.4), blurRadius: 8, spreadRadius: 2)],
      ),
      child: const Icon(Icons.directions_car_rounded, color: Colors.white, size: 12),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary.withOpacity(0.06)
      ..strokeWidth = 1;
    const spacing = 30.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StatusDot extends StatelessWidget {
  final Color color;
  final String label;
  const _StatusDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _MetricBox extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _MetricBox({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13)),
              Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }
}

class _CheckItem extends StatelessWidget {
  final String text;
  final int delay;
  final bool visible;
  const _CheckItem({required this.text, required this.delay, required this.visible});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(color: AppColors.accentGreen.withOpacity(0.12), shape: BoxShape.circle),
            child: const Icon(Icons.check_rounded, color: AppColors.accentGreen, size: 14),
          ),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
        ],
      ),
    ).animate(target: visible ? 1 : 0).fadeIn(duration: 600.ms, delay: delay.ms).slideX(begin: 0.2, end: 0);
  }
}
