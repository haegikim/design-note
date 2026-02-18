import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../features/auth/data/auth_repository.dart';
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

final apiBaseUrlProvider = Provider<String>((ref) => 'http://localhost:8000');

final dioProvider = Provider<Dio>((ref) {
  final baseUrl = ref.watch(apiBaseUrlProvider);
  return Dio(BaseOptions(baseUrl: baseUrl));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return AuthRepository(dio);
});

final authTokenProvider = StateProvider<String?>((ref) => null);

// Helper to init Isar
Future<Isar> initIsar() async {
  final dir = await getApplicationDocumentsDirectory();
  return await Isar.open(
    [JournalEntrySchema],
    directory: dir.path,
  );
}
