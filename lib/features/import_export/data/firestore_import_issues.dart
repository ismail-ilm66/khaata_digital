import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

import '../../settings/data/diagnostics.dart';
import '../../settings/domain/setting_key.dart';
import '../../settings/domain/settings_repository.dart';
import '../domain/import_issue.dart';

/// Import issues go to the `importIssues` collection, read in the admin
/// panel. Like feedback, the rules let the app add one and nothing else.
@prod
@LazySingleton(as: ImportIssues)
class FirestoreImportIssues implements ImportIssues {
  FirestoreImportIssues(this._diagnostics, this._settings);

  final Diagnostics _diagnostics;
  final SettingsRepository _settings;

  @override
  Future<String?> report(ImportIssue i) async {
    try {
      // Kept on the phone at once and sent when it's online.
      final ref = FirebaseFirestore.instance.collection('importIssues').doc();
      ref.set({
        'problem': i.problem,
        'step': i.step,
        'reason': i.reason,
        'format': i.format,
        'extension': i.extension,
        'sheets': i.sheets,
        'header': i.header,
        'headerRow': i.headerRow,
        'rows': i.rows,
        'records': i.records,
        'unreadable': i.unreadable,
        'unpaired': i.unpaired,
        'appVersion': await _diagnostics.appVersion(),
        'system':
            '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
        'language': await _settings.read(SettingKey.locale),
        'country': await _settings.read(SettingKey.country),
        'createdAt': FieldValue.serverTimestamp(),
      }).ignore();
      return ref.id;
    } catch (_) {
      return null;
    }
  }
}

/// Keeps what would have been sent: for tests.
@test
@LazySingleton(as: ImportIssues)
class RecordingImportIssues implements ImportIssues {
  final List<ImportIssue> sent = [];

  @override
  Future<String?> report(ImportIssue issue) async {
    sent.add(issue);
    return 'issue${sent.length}';
  }
}
