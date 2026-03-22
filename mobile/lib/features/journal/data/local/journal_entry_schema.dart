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

  // Image (Optional)
  String? imagePath;

  // Sync status
  @Index()
  bool isSynced = false;

  bool get isPendingSync => !isSynced;

  @Index(unique: true)
  late String clientEntryId;

  Map<String, dynamic> toJson() {
    return {
      "entry_date": entryDate.toIso8601String(),
      "good_text": goodText ?? "",
      "bad_text": badText ?? "",
      "proposed_change_text": proposedChangeText ?? "",
      "venue_name": venueName,
      "lat": lat,
      "lng": lng,
      "client_entry_id": clientEntryId,
    };
  }
}
