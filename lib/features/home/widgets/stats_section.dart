import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';
import '../../../core/app_theme.dart';
import '../../../core/reveal.dart';

/// Placeholder numbers. In Phase 3 these come from GET /api/v1/ops/summary.
class StatsSection extends StatelessWidget {
  const StatsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width > 820;
    final items = const [
      (128.0, 0, '', 'flights scheduled today'),
      (96.8, 1, '%', 'departed on time'),
      (42.0, 0, 'K', 'passengers carried'),
      (20.0, 0, '', 'aircraft in service'),
    ];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: wide ? 80 : 24, vertical: 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 64, runSpacing: 40,
            children: [
              for (final (i, it) in items.indexed)
                Reveal(
                  delay: Duration(milliseconds: i * 120),
                  child: SizedBox(
                    width: wide ? 220 : 150,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CountUp(
                          value: it.$1, decimals: it.$2, suffix: it.$3,
                          style: AppTheme.display(wide ? 72 : 48, color: AppColors.gold),
                        ),
                        const SizedBox(height: 6),
                        Text(it.$4, style: const TextStyle(color: AppColors.silver)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 28),
          Text('Simulated data. Your airline connects here through the ingest API.',
              style: TextStyle(color: AppColors.silver.withOpacity(.5), fontSize: 12)),
        ],
      ),
    );
  }
}
