import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/places_repository.dart';
import '../domain/place.dart';

// View Controller / Provider
final placesFutureProvider = FutureProvider.autoDispose<List<Place>>((ref) async {
  final repo = ref.watch(placesRepositoryProvider);
  // Hardcoded Seoul center for MVP
  return repo.searchPlaces(37.5665, 126.9780);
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
                  leading: const Icon(Icons.place, color: Colors.blue),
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
