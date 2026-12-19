
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/destination.dart';
import '../repositories/destination_repository.dart';

final destinationRepositoryProvider =
Provider<DestinationRepository>((ref) {
  return DestinationRepository();
});

final destinationsProvider =
AsyncNotifierProvider<DestinationsNotifier, List<Destination>>(
  DestinationsNotifier.new,
);

class DestinationsNotifier extends AsyncNotifier<List<Destination>> {
  @override
  Future<List<Destination>> build() async {
    final repository = ref.watch(destinationRepositoryProvider);
    return repository.getDestinations();
  }

  Future<void> refreshDestinations() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(
          () => ref.read(destinationRepositoryProvider).getDestinations(),
    );
  }
}
