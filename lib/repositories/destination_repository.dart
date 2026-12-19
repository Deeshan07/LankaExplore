import '../models/destination.dart';
import '../services/firestore_service.dart';

class DestinationRepository {
  DestinationRepository({
    FirestoreService? firestoreService,
  }) : _firestoreService =
      firestoreService ?? FirestoreService.instance;

  final FirestoreService _firestoreService;

  Future<List<Destination>> getDestinations() async {
    final destinationMaps =
    await _firestoreService.getDestinationsWithOfflineFallback();

    return destinationMaps
        .map((map) => Destination.fromMap(map))
        .toList();
  }
}
