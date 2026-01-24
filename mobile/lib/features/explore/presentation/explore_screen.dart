import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/places_repository.dart';
import '../domain/place.dart';

import '../../../core/constants.dart';

// View Controller / Provider
final placesFutureProvider = FutureProvider.autoDispose<List<Place>>((ref) async {
  final repo = ref.watch(placesRepositoryProvider);
  return repo.searchPlaces(AppConstants.seoulLat, AppConstants.seoulLng);
});

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placesAsync = ref.watch(placesFutureProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Explore Design Spots')),
      body: placesAsync.when(
        data: (places) {
          if (places.isEmpty) {
            return const Center(child: Text('No places found nearby.'));
          }
          return ListView.builder(
            itemCount: places.length,
            itemBuilder: (context, index) {
              final place = places[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: Icon(
                    Icons.place, 
                    color: Theme.of(context).primaryColor,
                    semanticLabel: 'Place Icon',
                  ),
                  title: Text(place.name),
                  subtitle: Text('${place.category} • ${place.address}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // TODO: Navigate to details or map view
                  },
                ),
              );
            },
          );
        },
        error: (err, stack) => Center(child: Text('Error: $err')),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
