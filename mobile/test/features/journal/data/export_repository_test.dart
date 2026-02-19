import 'package:design_note/features/journal/data/export_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDio extends Mock implements Dio {}

void main() {
  late _MockDio dio;

  setUp(() {
    dio = _MockDio();
  });

  test('downloadCsv fetches csv text from export endpoint', () async {
    when(
      () => dio.get(
        any(),
        options: any(named: 'options'),
      ),
    ).thenAnswer(
      (_) async => Response(
        requestOptions: RequestOptions(path: '/export/csv'),
        statusCode: 200,
        data: 'entry_date,good_text\n2026-02-18T10:00:00,A entry\n',
      ),
    );

    final repository = ExportRepository(dio);
    final csv = await repository.downloadCsv();

    expect(csv, contains('entry_date,good_text'));
    verify(
      () => dio.get(
        '/export/csv',
        options: any(named: 'options'),
      ),
    ).called(1);
  });
}

