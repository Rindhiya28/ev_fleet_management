import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../../../core/theme/app_colors.dart';

class TestimonialsSection extends StatefulWidget {
  const TestimonialsSection({super.key});

  @override
  State<TestimonialsSection> createState() => _TestimonialsSectionState();
}

class _TestimonialsSectionState extends State<TestimonialsSection> {
  bool _visible = false;

  static const testimonials = [
    {
      'name': 'Sarah Chen',
      'role': 'Fleet Operations Director',
      'company': 'GreenLogistics Inc.',
      'quote': 'EVFleet Pro transformed how we manage our 120-vehicle fleet. The predictive maintenance alone saved us ₹1.8L in the first year. The real-time dashboard is simply outstanding.',
      'rating': 5,
      'initials': 'SC',
      'color': AppColors.primary,
    },
    {
      'name': 'Marcus Johnson',
      'role': 'VP of Transportation',
      'company': 'UrbanDeliver Co.',
      'quote': 'The route optimization feature reduced our energy costs by 28%. Our drivers love the app and fleet managers finally have full visibility. Game-changing platform.',
      'rating': 5,
      'initials': 'MJ',
      'color': AppColors.accentGreen,
    },
    {
      'name': 'Priya Patel',
      'role': 'Chief Operations Officer',
      'company': 'CityRide Fleet',
      'quote': 'Battery health monitoring reduced breakdowns by 67%. The ROI was visible within 3 months of deployment across our entire South India fleet.',
      'rating': 5,
      'initials': 'PP',
      'color': AppColors.accent,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return VisibilityDetector(
      key: const Key('testimonials'),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.1 && !_visible) setState(() => _visible = true);
      },
      child: Container(
        color: AppColors.sectionAlt,
        padding: EdgeInsets.symmetric(vertical: 100, horizontal: isMobile ? 24 : 80),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.accentOrange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: AppColors.accentOrange.withOpacity(0.3)),
              ),
              child: const Text('CUSTOMER STORIES',
                  style: TextStyle(color: AppColors.accentOrange, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 2)),
            ).animate(target: _visible ? 1 : 0).fadeIn(duration: 600.ms),
            const SizedBox(height: 20),
            const Text(
              'Loved by fleet managers\nworldwide',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 42, fontWeight: FontWeight.w800, letterSpacing: -1, height: 1.2),
              textAlign: TextAlign.center,
            ).animate(target: _visible ? 1 : 0).fadeIn(duration: 600.ms, delay: 200.ms),
            const SizedBox(height: 60),
            LayoutBuilder(
              builder: (context, constraints) {
                final count = constraints.maxWidth > 900 ? 3 : constraints.maxWidth > 580 ? 2 : 1;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: count,
                    mainAxisSpacing: 20,
                    crossAxisSpacing: 20,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: testimonials.length,
                  itemBuilder: (context, i) {
                    return _TestimonialCard(testimonial: testimonials[i], delay: i * 150, visible: _visible);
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

class _TestimonialCard extends StatefulWidget {
  final Map<String, dynamic> testimonial;
  final int delay;
  final bool visible;
  const _TestimonialCard({required this.testimonial, required this.delay, required this.visible});

  @override
  State<_TestimonialCard> createState() => _TestimonialCardState();
}

class _TestimonialCardState extends State<_TestimonialCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.testimonial['color'] as Color;
    final rating = widget.testimonial['rating'] as int;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _hovered ? color.withOpacity(0.3) : AppColors.borderColor),
          boxShadow: _hovered
              ? [BoxShadow(color: color.withOpacity(0.1), blurRadius: 24, offset: const Offset(0, 8))]
              : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: List.generate(rating, (i) => const Padding(
                padding: EdgeInsets.only(right: 3),
                child: Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 18),
              )),
            ),
            const SizedBox(height: 16),
            Icon(Icons.format_quote_rounded, color: color.withOpacity(0.4), size: 28),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                widget.testimonial['quote'] as String,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.7),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [color, color.withOpacity(0.7)]),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(widget.testimonial['initials'] as String,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.testimonial['name'] as String,
                        style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 14)),
                    Text(widget.testimonial['role'] as String,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                    Text(widget.testimonial['company'] as String,
                        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate(target: widget.visible ? 1 : 0)
        .fadeIn(duration: 700.ms, delay: widget.delay.ms)
        .slideY(begin: 0.3, end: 0);
  }
}
