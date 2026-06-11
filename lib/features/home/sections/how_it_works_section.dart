import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../../../core/theme/app_colors.dart';

class HowItWorksSection extends StatefulWidget {
  const HowItWorksSection({super.key});

  @override
  State<HowItWorksSection> createState() => _HowItWorksSectionState();
}

class _HowItWorksSectionState extends State<HowItWorksSection> {
  bool _visible = false;

  static const steps = [
    {
      'step': '01',
      'title': 'Create Your Account',
      'description': 'Sign up with your business email, verify your identity, and set up your organization profile.',
      'icon': Icons.person_add_rounded,
      'color': AppColors.primary,
    },
    {
      'step': '02',
      'title': 'Register Your EVs',
      'description': 'Add your vehicle fleet with make, model, VIN, battery capacity, and connect them to our system.',
      'icon': Icons.directions_car_rounded,
      'color': AppColors.accentGreen,
    },
    {
      'step': '03',
      'title': 'Assign Drivers',
      'description': 'Create driver profiles, assign vehicles, and set up behavior monitoring and performance targets.',
      'icon': Icons.badge_rounded,
      'color': AppColors.accent,
    },
    {
      'step': '04',
      'title': 'Monitor & Optimize',
      'description': 'Access your live dashboard, receive AI-powered insights, and reduce operational costs continuously.',
      'icon': Icons.bar_chart_rounded,
      'color': Color(0xFF7C3AED),
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return VisibilityDetector(
      key: const Key('how-it-works'),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.1 && !_visible) setState(() => _visible = true);
      },
      child: Container(
        color: Colors.white,
        padding: EdgeInsets.symmetric(vertical: 100, horizontal: isMobile ? 24 : 80),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: AppColors.accent.withOpacity(0.3)),
              ),
              child: const Text('HOW IT WORKS',
                  style: TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 2)),
            ).animate(target: _visible ? 1 : 0).fadeIn(duration: 600.ms),
            const SizedBox(height: 20),
            const Text(
              'Get started in 4 simple steps',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 42, fontWeight: FontWeight.w800, letterSpacing: -1),
              textAlign: TextAlign.center,
            ).animate(target: _visible ? 1 : 0).fadeIn(duration: 600.ms, delay: 200.ms),
            const SizedBox(height: 12),
            const Text(
              'From setup to full fleet monitoring in less than 30 minutes',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
              textAlign: TextAlign.center,
            ).animate(target: _visible ? 1 : 0).fadeIn(duration: 600.ms, delay: 300.ms),
            const SizedBox(height: 64),
            isMobile ? _buildMobileSteps() : _buildDesktopSteps(),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopSteps() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: steps.asMap().entries.map((e) {
        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: _StepCard(step: e.value, index: e.key, visible: _visible),
              ),
              if (e.key < steps.length - 1)
                Padding(
                  padding: const EdgeInsets.only(top: 28),
                  child: Container(
                    width: 30,
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          (steps[e.key]['color'] as Color).withOpacity(0.5),
                          (steps[e.key + 1]['color'] as Color).withOpacity(0.5),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMobileSteps() {
    return Column(
      children: steps.asMap().entries.map((e) {
        return Column(
          children: [
            _StepCard(step: e.value, index: e.key, visible: _visible),
            if (e.key < steps.length - 1)
              Container(
                width: 2,
                height: 32,
                margin: const EdgeInsets.only(left: 28),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      (steps[e.key]['color'] as Color).withOpacity(0.4),
                      (steps[e.key + 1]['color'] as Color).withOpacity(0.4),
                    ],
                  ),
                ),
              ),
          ],
        );
      }).toList(),
    );
  }
}

class _StepCard extends StatelessWidget {
  final Map<String, dynamic> step;
  final int index;
  final bool visible;
  const _StepCard({required this.step, required this.index, required this.visible});

  @override
  Widget build(BuildContext context) {
    final color = step['color'] as Color;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderColor),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [color, color.withOpacity(0.7)]),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: color.withOpacity(0.25), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Icon(step['icon'] as IconData, color: Colors.white, size: 24),
              ),
              const Spacer(),
              Text(
                step['step'] as String,
                style: TextStyle(color: color.withOpacity(0.3), fontSize: 28, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(step['title'] as String,
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(step['description'] as String,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.6)),
        ],
      ),
    ).animate(target: visible ? 1 : 0)
        .fadeIn(duration: 600.ms, delay: (index * 120).ms)
        .slideY(begin: 0.3, end: 0);
  }
}
