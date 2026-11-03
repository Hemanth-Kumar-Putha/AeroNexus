import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/app_colors.dart';
import '../../../core/app_theme.dart';

class NavBar extends StatelessWidget {
  const NavBar({super.key, required this.scroll, required this.onNav});
  final ScrollController scroll;
  final void Function(int) onNav;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width > 820;
    return Positioned(
      top: 0, left: 0, right: 0,
      child: AnimatedBuilder(
        animation: scroll,
        builder: (_, __) {
          final solid = scroll.hasClients && scroll.offset > 60;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: EdgeInsets.symmetric(horizontal: wide ? 56 : 20, vertical: 18),
            decoration: BoxDecoration(
              color: solid ? AppColors.navy.withOpacity(.94) : Colors.transparent,
              border: Border(
                bottom: BorderSide(
                  color: solid ? AppColors.gold.withOpacity(.25) : Colors.transparent,
                ),
              ),
            ),
            child: Row(
              children: [
                Text('SkyLink', style: AppTheme.display(28)),
                const SizedBox(width: 6),
                Text('Airways',
                    style: AppTheme.display(28, color: AppColors.gold)),
                const Spacer(),
                if (wide) ...[
                  _link('Overview', () => onNav(1)),
                  _link('Network', () => onNav(2)),
                  _link('Fleet', () => onNav(3)),
                  const SizedBox(width: 24),
                ],
                OutlinedButton(
                  onPressed: () => context.go('/login'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.gold,
                    side: const BorderSide(color: AppColors.gold),
                    shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(2))),
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                  ),
                  child: const Text('Sign in'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _link(String t, VoidCallback f) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: TextButton(
          onPressed: f,
          style: TextButton.styleFrom(foregroundColor: AppColors.silver),
          child: Text(t),
        ),
      );
}
