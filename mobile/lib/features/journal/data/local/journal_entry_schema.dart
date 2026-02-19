import 'package:isar/isar.dart';

part 'journal_entry_schema.g.dart';

@collection
class JournalEntry {
  Id id = Isar.autoIncrement;

  @Index()
  late DateTime entryDate;

  late DateTime createdAt;

  late String status; // 'draft', 'submitted'

  // Critique Fields
  String? goodText;
  String? badText;
  String? proposedChangeText;

  // Location (Optional)
  double? lat;
  double? lng;
  String? venueName;

  // Sync status
  @Index()
  bool isSynced = false;

  bool get isPendingSync => !isSynced;

  @Index(unique: true)
  late String clientEntryId;
}
