import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../features/journal/data/local/journal_entry_schema.dart';
import '../features/journal/data/journal_repository.dart';

// Independent provider for Isar (must be initialized in main.dart)
final isarProvider = Provider<Isar>((ref) {
  throw UnimplementedError('Isar must be initialized in main()');
});

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return JournalRepository(isar);
});

// Helper to init Isar
Future<Isar> initIsar() async {
  final dir = await getApplicationDocumentsDirectory();
  return await Isar.open(
    [JournalEntrySchema],
    directory: dir.path,
  );
}
