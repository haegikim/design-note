import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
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
        await syncEntry(entry);
        await repository.markEntrySynced(entry);
      } catch (e) {
        // Keep pending for next retry cycle.
      }
    }
  }

  Future<void> syncEntry(JournalEntry entry) async {
    String? storageKey;
    if (entry.imagePath != null) {
      storageKey = await _uploadImage(entry.imagePath!);
      if (storageKey == null) {
        throw Exception('Failed to upload image for entry ${entry.clientEntryId}');
      }
    }

    final payload = entry.toJson();
    payload['images'] = storageKey != null ? [{"storage_key": storageKey}] : [];

    final response = await dio.post(
      '/api/v1/journals/sync',
      data: payload,
      options: Options(
        headers: {'Idempotency-Key': entry.clientEntryId},
      ),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      entry.isSynced = true;
    }
  }

  Future<String?> _uploadImage(String localPath) async {
    final file = File(localPath);
    if (!await file.exists()) return null;

    final filename = p.basename(localPath);
    final contentType = _getContentType(filename);

    final presignResponse = await dio.post(
      '/api/v1/uploads/presign',
      data: {
        'filename': filename,
        'content_type': contentType,
      },
    );

    if (presignResponse.statusCode != 200) return null;

    final data = presignResponse.data;
    final uploadUrl = data['upload_url'];
    final storageKey = data['storage_key'];
    final headers = Map<String, dynamic>.from(data['headers']);

    final uploadResponse = await dio.put(
      uploadUrl,
      data: file.openRead(),
      options: Options(
        headers: {
          ...headers,
          'Content-Type': contentType,
          'Content-Length': await file.length(),
        },
      ),
    );

    if (uploadResponse.statusCode != 200) return null;

    return storageKey;
  }

  String _getContentType(String filename) {
    final ext = p.extension(filename).toLowerCase();
    if (ext == '.jpg' || ext == '.jpeg') return 'image/jpeg';
    if (ext == '.png') return 'image/png';
    return 'application/octet-stream';
  }
}
