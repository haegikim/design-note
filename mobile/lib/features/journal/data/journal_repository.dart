import 'package:isar/isar.dart';
import 'package:uuid/uuid.dart';
import 'local/journal_entry_schema.dart';

abstract class SyncQueueRepository {
  Future<List<JournalEntry>> getPendingSyncEntries();
  Future<void> markEntrySynced(JournalEntry entry);
}

class JournalRepository implements SyncQueueRepository {
  final Isar isar;
  final Uuid _uuid = const Uuid();

  JournalRepository(this.isar);

  Future<void> saveEntry({
    required DateTime entryDate,
    required String good,
    required String bad,
    required String change,
    String? venueName,
    double? lat,
    double? lng,
  }) async {
    final entry = JournalEntry()
      ..entryDate = entryDate
      ..createdAt = DateTime.now()
      ..status = 'submitted' // For now, direct submit
      ..goodText = good
      ..badText = bad
      ..proposedChangeText = change
      ..venueName = venueName
      ..lat = lat
      ..lng = lng
      ..isSynced = false
      ..clientEntryId = _uuid.v4();

    await isar.writeTxn(() async {
      await isar.journalEntrys.put(entry);
    });
  }

  Future<List<JournalEntry>> getEntriesForWeek(DateTime startOfWeek) async {
    final endOfWeek = startOfWeek.add(const Duration(days: 7));
    return isar.journalEntrys
        .filter()
        .entryDateBetween(startOfWeek, endOfWeek)
        .findAll();
  }

  @override
  Future<List<JournalEntry>> getPendingSyncEntries() async {
    return isar.journalEntrys.filter().isSyncedEqualTo(false).findAll();
  }

  @override
  Future<void> markEntrySynced(JournalEntry entry) async {
    await isar.writeTxn(() async {
      entry.isSynced = true;
      await isar.journalEntrys.put(entry);
    });
  }
}
