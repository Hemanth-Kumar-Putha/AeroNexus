import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import 'widgets/fleet_section.dart';
import 'widgets/footer.dart';
import 'widgets/hero_section.dart';
import 'widgets/nav_bar.dart';
import 'widgets/network_section.dart';
import 'widgets/stats_section.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scroll = ScrollController();
  final _sections = List.generate(4, (_) => GlobalKey());

  void _jump(int i) => Scrollable.ensureVisible(
        _sections[i].currentContext!,
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeInOutCubic,
      );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scroll,
            child: Column(
              children: [
                HeroSection(scroll: _scroll, key: _sections[0]),
                StatsSection(key: _sections[1]),
                NetworkSection(key: _sections[2]),
                FleetSection(key: _sections[3]),
                const Footer(),
              ],
            ),
          ),
          NavBar(scroll: _scroll, onNav: _jump),
        ],
      ),
    );
  }
}
