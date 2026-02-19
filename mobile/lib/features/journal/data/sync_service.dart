import 'package:dio/dio.dart';
import 'package:isar/isar.dart';
import 'journal_repository.dart';
import 'local/journal_entry_schema.dart';

class SyncService {
  final SyncQueueRepository repository;
  final Dio dio;

  SyncService({required this.repository, required this.dio});

  Future<void> syncPendingEntries() async {
    final pendingEntries = await repository.getPendingSyncEntries();

    for (final entry in pendingEntries) {
      try {
        await _uploadEntry(entry);
        await repository.markEntrySynced(entry);
      } catch (e) {
        // Keep pending for next retry cycle.
      }
    }
  }

  Future<void> _uploadEntry(JournalEntry entry) async {
    final payload = {
      "entry_date": entry.entryDate.toIso8601String(),
      "good_text": entry.goodText ?? "",
      "bad_text": entry.badText ?? "",
      "proposed_change_text": entry.proposedChangeText ?? "",
      "venue_name": entry.venueName,
      "lat": entry.lat,
      "lng": entry.lng,
      "client_entry_id": entry.clientEntryId
    };

    await dio.post(
      '/journals/',
      data: payload,
      options: Options(
        headers: {'Idempotency-Key': entry.clientEntryId},
      ),
    );
  }
}
