import 'dart:async';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

import '../../settings/data/diagnostics.dart';
import '../domain/import_issue.dart';

/// A file the user agreed to send (DECISIONS #200): `importFiles/{id}`
/// with its size and the import report it belongs to, and the bytes in
/// `chunks/{i}` (a document holds at most 1 MiB), all in one batch. The
/// rules let the app add one and nothing else; only the admins read or
/// delete it, and they delete it once the import is fixed.
@prod
@LazySingleton(as: ImportFiles)
class FirestoreImportFiles implements ImportFiles {
  FirestoreImportFiles(this._diagnostics);

  final Diagnostics _diagnostics;

  static const chunkBytes = 900 * 1024;

  @override
  Future<FileSendResult> send({
    required String name,
    required List<int> bytes,
    String issueId = '',
    String format = '',
  }) async {
    if (bytes.length > ImportFiles.maxBytes) throw const ImportFileTooLarge();
    final db = FirebaseFirestore.instance;
    final file = db.collection('importFiles').doc();
    final data = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
    final chunks = (data.length / chunkBytes).ceil().clamp(1, 1 << 10);
    final dot = name.lastIndexOf('.');
    final ext = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
    final batch = db.batch()
      ..set(file, {
        'name': name.length <= 120 ? name : name.substring(0, 120),
        'extension': ext.length <= 10 ? ext : ext.substring(0, 10),
        'size': data.length,
        'chunks': chunks,
        'issueId': issueId,
        'format': format,
        'appVersion': await _diagnostics.appVersion(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    for (var i = 0; i < chunks; i++) {
      final end = (i + 1) * chunkBytes;
      batch.set(file.collection('chunks').doc('$i'), {
        'i': i,
        'data': Blob(
          Uint8List.sublistView(
            data,
            i * chunkBytes,
            end > data.length ? data.length : end,
          ),
        ),
      });
    }
    final write = batch.commit()..ignore();
    try {
      await write.timeout(const Duration(seconds: 30));
      return FileSendResult.sent;
    } on TimeoutException {
      // Kept on the phone; Firestore sends it once it's online.
      return FileSendResult.queued;
    }
  }
}

/// Keeps what would have been sent: for tests.
@test
@LazySingleton(as: ImportFiles)
class RecordingImportFiles implements ImportFiles {
  final List<({String name, List<int> bytes, String issueId, String format})>
  sent = [];

  @override
  Future<FileSendResult> send({
    required String name,
    required List<int> bytes,
    String issueId = '',
    String format = '',
  }) async {
    if (bytes.length > ImportFiles.maxBytes) throw const ImportFileTooLarge();
    sent.add((name: name, bytes: bytes, issueId: issueId, format: format));
    return FileSendResult.sent;
  }
}
