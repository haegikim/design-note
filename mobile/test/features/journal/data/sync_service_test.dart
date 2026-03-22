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

JournalEntry _entry({required String id}) {
  return JournalEntry()
    ..entryDate = DateTime(2026, 1, 1)
    ..createdAt = DateTime(2026, 1, 1)
    ..status = 'submitted'
    ..goodText = 'good'
    ..badText = 'bad'
    ..proposedChangeText = 'change'
    ..clientEntryId = id
    ..isSynced = false;
}

void main() {
  late _MockDio dio;

  setUpAll(() {
    registerFallbackValue(Options());
  });

  setUp(() {
    dio = _MockDio();
  });

  test('failed sync stays pending and later retry marks synced once', () async {
    final repo = _FakeSyncRepository([_entry(id: 'abc-123')]);
    final service = SyncService(repository: repo, dio: dio);

    when(
      () => dio.post(
        any(),
        data: any(named: 'data'),
        options: any(named: 'options'),
      ),
    ).thenThrow(DioException(requestOptions: RequestOptions(path: '/api/v1/journals/sync')));

    await service.syncPendingEntries();

    expect(repo.entries.first.isSynced, false);
    expect(repo.markSyncedCalls, 0);

    when(
      () => dio.post(
        any(),
        data: any(named: 'data'),
        options: any(named: 'options'),
      ),
    ).thenAnswer(
      (_) async => Response(
        requestOptions: RequestOptions(path: '/api/v1/journals/sync'),
        statusCode: 200,
        data: {},
      ),
    );

    await service.syncPendingEntries();

    expect(repo.entries.first.isSynced, true);
    expect(repo.markSyncedCalls, 1);
  });

  test('sends Idempotency-Key header from clientEntryId', () async {
    final repo = _FakeSyncRepository([_entry(id: 'idem-456')]);
    final service = SyncService(repository: repo, dio: dio);

    when(
      () => dio.post(
        any(),
        data: any(named: 'data'),
        options: any(named: 'options'),
      ),
    ).thenAnswer(
      (_) async => Response(
        requestOptions: RequestOptions(path: '/journals/'),
        statusCode: 200,
        data: {},
      ),
    );

    await service.syncPendingEntries();

    final captured = verify(
      () => dio.post(
        '/api/v1/journals/sync',
        data: any(named: 'data'),
        options: captureAny(named: 'options'),
      ),
    ).captured.single as Options;

    expect(captured.headers?['Idempotency-Key'], 'idem-456');
  });
}
