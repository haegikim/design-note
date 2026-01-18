import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/place.dart';

// Provider definition
final placesRepositoryProvider = Provider<PlacesRepository>((ref) {
  // In a real app, we'd get Dio from a shared provider
  return PlacesRepository(Dio(BaseOptions(baseUrl: 'http://localhost:8000'))); 
});

class PlacesRepository {
  final Dio dio;

  PlacesRepository(this.dio);

  Future<List<Place>> searchPlaces(double lat, double lng) async {
    try {
      final response = await dio.get(
        '/places/search',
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
