import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/domain/token.dart';
import '../features/journal/data/local/journal_entry_schema.dart';
import '../features/journal/data/journal_repository.dart';

// Independent provider for Isar (nullable for Web/Mock)
final isarProvider = Provider<Isar?>((ref) => null);

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return JournalRepository(isar);
});

// Supports --dart-define=API_BASE_URL=... with localhost fallback
final apiBaseUrlProvider = Provider<String>((ref) => 
    const String.fromEnvironment('API_BASE_URL', defaultValue: 'http://127.0.0.1:8000'));

final dioProvider = Provider<Dio>((ref) {
  final baseUrl = ref.watch(apiBaseUrlProvider);
  final token = ref.watch(authTokenProvider);
  final dio = Dio(BaseOptions(baseUrl: baseUrl));
  if (token != null) {
    dio.options.headers['Authorization'] = 'Bearer ${token.accessToken}';
  }
  return dio;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return AuthRepository(dio);
});

final authTokenProvider = StateProvider<Token?>((ref) => null);

// Helper to init Isar safely across Web / Mobile / Desktop
Future<Isar?> initIsar() async {
  if (kIsWeb) {
    return null;
  }
  try {
    final dir = await getApplicationDocumentsDirectory();
    return await Isar.open(
      [JournalEntrySchema],
      directory: dir.path,
    );
  } catch (e) {
    debugPrint('Isar init skipped/failed: $e');
    return null;
  }
}

