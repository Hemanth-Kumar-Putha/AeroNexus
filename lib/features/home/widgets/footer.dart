import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';
import '../../../core/app_theme.dart';

class Footer extends StatelessWidget {
  const Footer({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 48),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.silver.withOpacity(.15))),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        runSpacing: 12,
        children: [
          Text('SkyLink Airways', style: AppTheme.display(24)),
          Text('Fictional airline for simulation. Not real flight data.',
              style: TextStyle(color: AppColors.silver.withOpacity(.6), fontSize: 12)),
        ],
      ),
    );
  }
}
