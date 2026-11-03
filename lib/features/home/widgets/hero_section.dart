import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/app_colors.dart';
import '../../../core/app_theme.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({super.key, required this.scroll});
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final wide = size.width > 820;
    return SizedBox(
      height: size.height < 640 ? 640 : size.height,
      width: double.infinity,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Parallax photo: moves at 35% of scroll speed.
            AnimatedBuilder(
              animation: scroll,
              builder: (_, child) {
                final o = scroll.hasClients ? scroll.offset : 0.0;
                return Transform.translate(offset: Offset(0, o * 0.35), child: child);
              },
              child: Image.asset(
                'assets/images/hero_aircraft.jpg',
                fit: BoxFit.cover,
                // Works before you add a photo: shows a deep sky gradient.
                errorBuilder: (_, __, ___) => const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF1B2B4D), Color(0xFF0A1020)],
                    ),
                  ),
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x990A1020), Color(0x330A1020), AppColors.navy],
                  stops: [0, .45, 1],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: wide ? 80 : 24),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: EdgeInsets.only(bottom: wide ? 120 : 80),
                  child: AnimatedBuilder(
                    animation: scroll,
                    builder: (_, child) {
                      final o = scroll.hasClients ? scroll.offset : 0.0;
                      final f = (1 - o / 400).clamp(0.0, 1.0);
                      return Opacity(opacity: f, child: child);
                    },
                    child: _Intro(wide: wide),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.wide});
  final bool wide;

  /// One orchestrated entrance: each line rises through a mask in sequence.
  Widget _line(String text, int i, TextStyle style) {
    return ClipRect(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 1, end: 0),
        duration: Duration(milliseconds: 1100 + i * 250),
        curve: Curves.easeOutExpo,
        builder: (_, v, child) => FractionalTranslation(translation: Offset(0, v), child: child),
        child: Text(text, style: style),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppTheme.display(wide ? 96 : 52);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 820),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _line('Every flight,', 0, s),
          _line('under control.', 1, s.copyWith(fontStyle: FontStyle.italic, color: AppColors.gold)),
          const SizedBox(height: 28),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 1600),
            curve: Curves.easeIn,
            builder: (_, v, child) => Opacity(opacity: v, child: child),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Text(
                    'See every departure, boarding gate, crew duty and aircraft in one operations view. Book, track and rebook in minutes.',
                    style: TextStyle(color: AppColors.silver, fontSize: 17, height: 1.6),
                  ),
                ),
                const SizedBox(height: 36),
                Wrap(
                  spacing: 16, runSpacing: 12,
                  children: [
                    FilledButton(
                      onPressed: () => context.go('/login'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: AppColors.navy,
                        shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(2))),
                        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                      ),
                      child: const Text('Open operations',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    OutlinedButton(
                      onPressed: () => context.go('/book'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.ivory,
                        side: BorderSide(color: AppColors.ivory.withOpacity(.4)),
                        shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(2))),
                        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                      ),
                      child: const Text('Book a flight'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
