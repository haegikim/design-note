import 'package:flutter_test/flutter_test.dart';
import 'package:design_note/features/explore/domain/place.dart';

void main() {
  group('Place', () {
    test('fromJson creates a valid Place object', () {
      final json = {
        'id': '1',
        'name': 'Design Plaza',
        'address': '123 Art St',
        'category': 'Architecture',
        'lat': 37.5,
        'lng': 127.0,
      };

      final place = Place.fromJson(json);

      expect(place.id, '1');
      expect(place.name, 'Design Plaza');
      expect(place.address, '123 Art St');
      expect(place.category, 'Architecture');
      expect(place.lat, 37.5);
      expect(place.lng, 127.0);
    });

    test('fromJson handles int for lat/lng by converting to double', () {
      final json = {
        'id': '2',
        'name': 'Museum',
        'address': '456 History Rd',
        'category': 'History',
        'lat': 38,
        'lng': 128,
      };

      final place = Place.fromJson(json);

      expect(place.lat, 38.0);
      expect(place.lng, 128.0);
    });
  });
}
