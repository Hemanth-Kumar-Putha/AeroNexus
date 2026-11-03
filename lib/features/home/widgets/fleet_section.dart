import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';
import '../../../core/app_theme.dart';
import '../../../core/reveal.dart';

class FleetSection extends StatelessWidget {
  const FleetSection({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width > 820;
    const fleet = [
      ('VT-SKA', 'Airbus A320', 'Boarding at HYD', 'Gate B4', AppColors.warn),
      ('VT-SKB', 'Airbus A320', 'Cruise, HYD to DEL', 'FL360', AppColors.ok),
      ('VT-SKC', 'Boeing 737-800', 'Maintenance check', 'Hangar 2', AppColors.bad),
    ];
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: wide ? 80 : 24, vertical: 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Reveal(child: Text('The fleet, right now', style: AppTheme.display(wide ? 56 : 40))),
          const SizedBox(height: 40),
          Wrap(
            spacing: 24, runSpacing: 24,
            children: [
              for (final (i, f) in fleet.indexed)
                Reveal(
                  delay: Duration(milliseconds: i * 150),
                  child: _AircraftCard(
                    reg: f.$1, type: f.$2, status: f.$3, extra: f.$4, color: f.$5,
                    width: wide ? 340 : double.infinity,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AircraftCard extends StatefulWidget {
  const _AircraftCard({
    required this.reg, required this.type, required this.status,
    required this.extra, required this.color, required this.width,
  });
  final String reg, type, status, extra;
  final Color color;
  final double width;
  @override
  State<_AircraftCard> createState() => _AircraftCardState();
}

class _AircraftCardState extends State<_AircraftCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        width: widget.width,
        transform: Matrix4.translationValues(0, _hover ? -6 : 0, 0),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: AppColors.graphite,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: _hover ? AppColors.gold.withOpacity(.7) : AppColors.silver.withOpacity(.15),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.reg, style: AppTheme.display(34)),
            const SizedBox(height: 2),
            Text(widget.type, style: const TextStyle(color: AppColors.silver)),
            const SizedBox(height: 28),
            Row(children: [
              Container(
                width: 8, height: 8,
                decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(widget.status)),
            ]),
            const SizedBox(height: 6),
            Text(widget.extra, style: TextStyle(color: AppColors.silver.withOpacity(.7), fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
