import 'package:dio/dio.dart';
import 'package:isar/isar.dart';
import 'journal_repository.dart';
import 'local/journal_entry_schema.dart';

class SyncService {
  final JournalRepository repository;
  final Dio dio;

  SyncService({required this.repository, required this.dio});

  Future<void> syncPendingEntries() async {
    // 1. Find unsynced entries
    final pendingEntries = await repository.isar.journalEntrys
        .filter()
        .isSyncedEqualTo(false)
        .findAll();

    for (final entry in pendingEntries) {
      try {
        await _uploadEntry(entry);
        
        // Mark as synced on success
        await repository.isar.writeTxn(() async {
          entry.isSynced = true;
          await repository.isar.journalEntrys.put(entry);
        });
      } catch (e) {
        // Log error or retry later
        // print('Failed to sync entry ${entry.id}: $e');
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

    await dio.post('/journals/', data: payload);
  }
}
