import 'dart:io';
import 'package:dio/dio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:design_note/features/journal/data/sync_service.dart';
import 'package:design_note/features/journal/data/journal_repository.dart';
import 'package:design_note/features/journal/data/local/journal_entry_schema.dart';

class _MockDio extends Mock implements Dio {}

class _FakeSyncRepository implements SyncQueueRepository {
  final List<JournalEntry> entries;
  int markSyncedCalls = 0;

  _FakeSyncRepository(this.entries);

  @override
  Future<List<JournalEntry>> getPendingSyncEntries() async {
    return entries.where((e) => !e.isSynced).toList();
  }

  @override
  Future<void> markEntrySynced(JournalEntry entry) async {
    markSyncedCalls += 1;
    entry.isSynced = true;
  }
}

void main() {
  late _MockDio dio;
  late Directory tempDir;

  setUpAll(() {
    registerFallbackValue(Options());
  });

  setUp(() async {
    dio = _MockDio();
    tempDir = await Directory.systemTemp.createTemp('sync_service_test');
  });

  tearDown(() async {
    await tempDir.delete(recursive: true);
  });

  test('uploads image before syncing entry', () async {
    final imageFile = File('${tempDir.path}/test_image.jpg');
    await imageFile.writeAsBytes([1, 2, 3]);

    final entry = JournalEntry()
      ..entryDate = DateTime(2026, 1, 1)
      ..createdAt = DateTime(2026, 1, 1)
      ..status = 'submitted'
      ..goodText = 'good'
      ..badText = 'bad'
      ..proposedChangeText = 'change'
      ..clientEntryId = 'img-123'
      ..imagePath = imageFile.path
      ..isSynced = false;

    final repo = _FakeSyncRepository([entry]);
    final service = SyncService(repository: repo, dio: dio);

    // Mock presign
    when(() => dio.post('/api/v1/uploads/presign', data: any(named: 'data')))
        .thenAnswer((_) async => Response(
              requestOptions: RequestOptions(path: '/api/v1/uploads/presign'),
              statusCode: 200,
              data: {
                'storage_key': 'users/1/test_image.jpg',
                'upload_url': 'http://minio/upload',
                'method': 'PUT',
                'headers': {'x-amz-meta-foo': 'bar'},
              },
            ));

    // Mock PUT to MinIO
    when(() => dio.put(
          'http://minio/upload',
          data: any(named: 'data'),
          options: any(named: 'options'),
        )).thenAnswer((_) async => Response(
          requestOptions: RequestOptions(path: 'http://minio/upload'),
          statusCode: 200,
        ));

    // Mock sync
    when(() => dio.post('/api/v1/journals/sync', data: any(named: 'data'), options: any(named: 'options')))
        .thenAnswer((_) async => Response(
              requestOptions: RequestOptions(path: '/api/v1/journals/sync'),
              statusCode: 200,
              data: {},
            ));

    await service.syncPendingEntries();

    expect(entry.isSynced, true);
    expect(repo.markSyncedCalls, 1);

    // Verify presign call
    verify(() => dio.post('/api/v1/uploads/presign', data: {
          'filename': 'test_image.jpg',
          'content_type': 'image/jpeg',
        })).called(1);

    // Verify PUT call
    final putCaptured = verify(() => dio.put(
          'http://minio/upload',
          data: any(named: 'data'),
          options: captureAny(named: 'options'),
        )).captured.single as Options;
    
    expect(putCaptured.headers?['x-amz-meta-foo'], 'bar');
    expect(putCaptured.headers?['Content-Type'], 'image/jpeg');

    // Verify sync call includes image storage key
    final syncCapturedData = verify(() => dio.post(
          '/api/v1/journals/sync',
          data: captureAny(named: 'data'),
          options: any(named: 'options'),
        )).captured.single as Map<String, dynamic>;

    expect(syncCapturedData['images'], [
      {'storage_key': 'users/1/test_image.jpg'}
    ]);
  });
}
