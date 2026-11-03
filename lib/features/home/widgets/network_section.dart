import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/app_colors.dart';
import '../../../core/app_theme.dart';
import '../../../core/reveal.dart';
import '../../network_map/domain/network_models.dart';
import '../../network_map/presentation/network_map.dart';
import '../../network_map/state/network_providers.dart';

/// Homepage network section. Everything shown here comes from the backend:
/// which airports exist, which are hubs, and whether each route runs through
/// a hub or point to point. The admin changes it; this redraws.
class NetworkSection extends ConsumerWidget {
  const NetworkSection({super.key});

  String _count(int n, String one, String many) => '$n ${n == 1 ? one : many}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = MediaQuery.of(context).size.width > 820;
    final net = ref.watch(networkProvider);

    return Container(
      color: AppColors.graphite,
      padding: EdgeInsets.symmetric(horizontal: wide ? 80 : 24, vertical: 100),
      child: net.when(
        loading: () => const SizedBox(
          height: 360,
          child: Center(child: CircularProgressIndicator(color: AppColors.gold)),
        ),
        error: (e, _) => const Text('Could not load the network.'),
        data: (data) => Reveal(child: _content(context, data, wide)),
      ),
    );
  }

  Widget _content(BuildContext context, NetworkData data, bool wide) {
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${_count(data.hubs.length, 'hub', 'hubs')}.\n${_count(data.airports.length, 'city', 'cities')}.',
          style: AppTheme.display(wide ? 64 : 44),
        ),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Text(
            data.hubs.isEmpty
                ? 'Busy city pairs fly direct. Tap an airport to see its routes.'
                : '${data.hubs.map((h) => h.city).join(' and ')} connect most of the network, while busy city pairs fly direct. Tap an airport to see its routes.',
            style: const TextStyle(color: AppColors.silver, height: 1.6, fontSize: 16),
          ),
        ),
        const SizedBox(height: 28),
        _legend(AppColors.gold, 'Through a hub'),
        const SizedBox(height: 8),
        _legend(AppColors.silver, 'Direct, point to point'),
        const SizedBox(height: 24),
        Text(
          data.isSample
              ? 'Showing sample data. Start the backend to load your real network.'
              : 'Loaded from the ${data.airlineName} API.',
          style: TextStyle(color: AppColors.silver.withValues(alpha: .5), fontSize: 12),
        ),
      ],
    );
    final map = NetworkMap(data: data);
    return wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 5, child: text),
              const SizedBox(width: 48),
              Expanded(flex: 6, child: map),
            ],
          )
        : Column(children: [text, const SizedBox(height: 40), map]);
  }

  Widget _legend(Color c, String t) => Row(children: [
        Container(width: 28, height: 2, color: c),
        const SizedBox(width: 12),
        Text(t, style: const TextStyle(color: AppColors.silver, fontSize: 13)),
      ]);
}
