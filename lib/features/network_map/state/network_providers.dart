import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../data/network_repository.dart';
import '../domain/network_models.dart';

final networkRepositoryProvider = Provider<NetworkRepository>(
  (ref) => ApiNetworkRepository(ref.watch(dioProvider)),
);

/// Loads the airline network from the backend. If the backend is down it
/// falls back to sample data (flagged with isSample) so the UI still works.
/// Refresh from anywhere with: ref.invalidate(networkProvider)
final networkProvider = FutureProvider<NetworkData>((ref) async {
  try {
    return await ref.watch(networkRepositoryProvider).fetchNetwork();
  } catch (_) {
    return SampleNetwork.data;
  }
});
