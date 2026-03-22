import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';
import '../domain/place.dart';

// Provider definition
final placesRepositoryProvider = Provider<PlacesRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return PlacesRepository(dio); 
});

class PlacesRepository {
  final Dio dio;

  PlacesRepository(this.dio);

  Future<List<Place>> searchPlaces(double lat, double lng) async {
    try {
      final response = await dio.get(
        '/api/v1/places/search',
        queryParameters: {'lat': lat, 'lng': lng},
      );

      final List data = response.data;
      return data.map((json) => Place.fromJson(json)).toList();
    } catch (e) {
      // Return empty list on error for now
      return [];
    }
  }
}
