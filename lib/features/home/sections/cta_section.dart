import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class CtaSection extends StatefulWidget {
  const CtaSection({super.key});

  @override
  State<CtaSection> createState() => _CtaSectionState();
}

class _CtaSectionState extends State<CtaSection> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return VisibilityDetector(
      key: const Key('cta-section'),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.2 && !_visible) setState(() => _visible = true);
      },
      child: Container(
        color: Colors.white,
        padding: EdgeInsets.symmetric(vertical: 80, horizontal: isMobile ? 24 : 80),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: isMobile ? 48 : 80, horizontal: isMobile ? 28 : 80),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1A6BFF), Color(0xFF0891B2)],
            ),
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.25),
                blurRadius: 50,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                ),
                child: const Text(
                  '🚀  START YOUR FREE TRIAL TODAY',
                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1),
                ),
              ).animate(target: _visible ? 1 : 0).fadeIn(duration: 600.ms),
              const SizedBox(height: 24),
              Text(
                isMobile ? 'Ready to transform\nyour EV fleet?' : 'Ready to transform\nyour EV fleet operations?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isMobile ? 32 : 52,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                  letterSpacing: -1,
                ),
                textAlign: TextAlign.center,
              ).animate(target: _visible ? 1 : 0).fadeIn(duration: 600.ms, delay: 200.ms),
              const SizedBox(height: 20),
              const Text(
                'Join 500+ companies already saving time and money.\nStart your 30-day free trial — no credit card required.',
                style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.6),
                textAlign: TextAlign.center,
              ).animate(target: _visible ? 1 : 0).fadeIn(duration: 600.ms, delay: 300.ms),
              const SizedBox(height: 40),
              Wrap(
                spacing: 16,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () => context.go(AppConstants.registerRoute),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 18),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
                    ),
                    child: const Text('Start Free Trial', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  ),
                  OutlinedButton(
                    onPressed: () => context.go(AppConstants.loginRoute),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 18),
                      side: const BorderSide(color: Colors.white38),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
                    ),
                    child: const Text('Sign In', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                  ),
                ],
              ).animate(target: _visible ? 1 : 0).fadeIn(duration: 600.ms, delay: 400.ms).slideY(begin: 0.3, end: 0),
              const SizedBox(height: 40),
              Wrap(
                spacing: 24,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  _TrustBadge(icon: Icons.security_rounded, text: 'Enterprise Security'),
                  _TrustBadge(icon: Icons.verified_rounded, text: 'ISO 27001 Certified'),
                  _TrustBadge(icon: Icons.support_agent_rounded, text: '24/7 Support'),
                  _TrustBadge(icon: Icons.sync_rounded, text: '99.9% Uptime SLA'),
                ],
              ).animate(target: _visible ? 1 : 0).fadeIn(duration: 600.ms, delay: 500.ms),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrustBadge extends StatelessWidget {
  final IconData icon;
  final String text;
  const _TrustBadge({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white60, size: 16),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(color: Colors.white60, fontSize: 13)),
      ],
    );
  }
}
