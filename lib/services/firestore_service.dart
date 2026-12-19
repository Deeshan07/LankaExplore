
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'database_service.dart';

class FirestoreService {
  FirestoreService._();

  static final FirestoreService instance = FirestoreService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _destinations =>
      _firestore.collection('destinations');

  Future<void> seedDestinations() async {
    final snapshot = await _destinations.limit(1).get();

    if (snapshot.docs.isNotEmpty) return;

    final destinations = [
      {
        'name': 'Sigiriya Rock Fortress',
        'district': 'Matale',
        'category': 'Culture',
        'description':
        'Explore the ancient rock fortress and its remarkable history.',
        'iconKey': 'account_balance',
      },
      {
        'name': 'Ella',
        'district': 'Badulla',
        'category': 'Nature',
        'description':
        'Enjoy beautiful mountain views, waterfalls and scenic railway journeys.',
        'iconKey': 'landscape',
      },
      {
        'name': 'Galle Fort',
        'district': 'Galle',
        'category': 'Culture',
        'description':
        'Discover the historic Dutch fort and its charming streets.',
        'iconKey': 'castle',
      },
      {
        'name': 'Mirissa',
        'district': 'Matara',
        'category': 'Beach',
        'description':
        'Relax on beautiful beaches and enjoy coastal activities.',
        'iconKey': 'beach_access',
      },
      {
        'name': 'Horton Plains',
        'district': 'Nuwara Eliya',
        'category': 'Nature',
        'description':
        'Discover scenic grasslands and the famous Worlds End viewpoint.',
        'iconKey': 'park',
      },
      {
        'name': 'Kitulgala',
        'district': 'Kegalle',
        'category': 'Adventure',
        'description':
        'Experience white-water rafting and outdoor adventures.',
        'iconKey': 'kayaking',
      },
      {
        'name': 'Kandy',
        'district': 'Kandy',
        'category': 'Culture',
        'description':
        'Visit the Temple of the Sacred Tooth Relic and explore the city.',
        'iconKey': 'temple_buddhist',
      },
      {
        'name': 'Unawatuna',
        'district': 'Galle',
        'category': 'Beach',
        'description':
        'Enjoy a relaxing coastal destination with beautiful beaches.',
        'iconKey': 'waves',
      },
    ];

    final batch = _firestore.batch();

    for (final destination in destinations) {
      final document = _destinations.doc(
        (destination['name'] as String)
            .toLowerCase()
            .replaceAll(' ', '_'),
      );

      batch.set(document, destination);
    }

    await batch.commit();
  }

  Future<List<Map<String, dynamic>>> getDestinations() async {
    final snapshot = await _destinations.orderBy('name').get();

    return snapshot.docs.map((document) {
      return {
        'id': document.id,
        ...document.data(),
      };
    }).toList();
  }

  Future<List<Map<String, dynamic>>>
  getDestinationsWithOfflineFallback() async {
    try {
      final onlineDestinations = await getDestinations();

      if (onlineDestinations.isNotEmpty) {
        await DatabaseService.instance.cacheDestinations(
          onlineDestinations,
        );

        debugPrint('Destinations loaded from Firestore.');
        return onlineDestinations;
      }

      debugPrint('Firestore returned no destinations.');
    } catch (error) {
      debugPrint('Firestore unavailable: $error');
      debugPrint('Trying SQLite offline cache...');
    }

    final cachedDestinations =
    await DatabaseService.instance.getCachedDestinations();

    if (cachedDestinations.isNotEmpty) {
      debugPrint('Destinations loaded from SQLite cache.');
      return cachedDestinations;
    }

    throw Exception(
      'No destinations available online or in the offline cache.',
    );
  }
}
