import 'package:flutter_test/flutter_test.dart';
import 'package:design_note/features/explore/data/places_repository.dart';
import 'package:dio/dio.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

void main() {
  test('PlacesRepository can be instantiated with Dio', () {
    final dio = MockDio();
    final repository = PlacesRepository(dio);
    expect(repository, isNotNull);
  });
}
