import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../lifecycle/system_screens.dart';

/// A file the user picked: its name and contents.
typedef PickedFile = ({String name, List<int> bytes});

/// The picked file couldn't be read: Android's picker says `unknown_path`
/// when it can't copy it in (a Google Drive file not on the phone yet, an
/// app that won't hand it over, a full phone) (Crashlytics, 1.1.2, #224).
class FileNotOpened implements Exception {
  const FileNotOpened(this.code);

  /// The picker's error code, or `read` when reading it failed.
  final String code;

  @override
  String toString() => 'FileNotOpened($code)';
}

/// The system "open" and "save" dialogs (Storage Access Framework on
/// Android, the Files app on iOS). Files saved here belong to the user and
/// survive uninstalling Kharcha. Also the share sheet, for a file made
/// on the spot.
abstract interface class FileGateway {
  /// Null when cancelled; throws [FileNotOpened] when the chosen file
  /// can't be read. Screens pick through `pickFile`, which says so.
  Future<PickedFile?> pick();

  /// False when cancelled.
  Future<bool> save({
    required String name,
    required List<int> bytes,
    required String mime,
  });

  /// Offers the file to other apps (WhatsApp, email…).
  Future<void> share({
    required String name,
    required List<int> bytes,
    required String mime,
  });
}

@prod
@LazySingleton(as: FileGateway)
class SystemFileGateway implements FileGateway {
  /// The open or save dialog in progress (including reading the picked
  /// file, which can take a while for a big one).
  Future<Object?>? _busy;

  /// Runs [dialog] unless one is already going: a second tap meanwhile
  /// gets [none]. Android refuses a second picker with `already_active`
  /// (Crashlytics, 1.0.11: "Choose file" tapped while a large file loaded).
  Future<T> _once<T>(Future<T> Function() dialog, T none) async {
    if (_busy != null) return none;
    final run = SystemScreens.show(dialog);
    _busy = run;
    try {
      return await run;
    } on PlatformException catch (e) {
      // Another app's picker can still be up.
      if (e.code == 'already_active') return none;
      rethrow;
    } finally {
      _busy = null;
    }
  }

  @override
  Future<PickedFile?> pick() => _once(() async {
    // Any type: Android can't filter by Kharcha's own extension, and
    // every reader checks the contents anyway.
    try {
      final f = await FilePicker.pickFile();
      if (f == null) return null;
      final bytes = await f.xFile.readAsBytes();
      return (name: f.name, bytes: bytes);
    } on PlatformException catch (e) {
      if (e.code == 'already_active') rethrow; // handled by [_once]
      throw FileNotOpened(e.code);
    } on FileSystemException {
      throw const FileNotOpened('read');
    }
  }, null);

  @override
  Future<bool> save({
    required String name,
    required List<int> bytes,
    required String mime,
  }) => _once(
    () async =>
        await FilePicker.saveFile(
          fileName: name,
          bytes: Uint8List.fromList(bytes),
          mimeType: mime,
        ) !=
        null,
    false,
  );

  @override
  Future<void> share({
    required String name,
    required List<int> bytes,
    required String mime,
  }) async {
    final dir = await getTemporaryDirectory();
    final path = p.join(dir.path, name);
    await File(path).writeAsBytes(bytes, flush: true);
    await SystemScreens.show(
      () => SharePlus.instance.share(
        ShareParams(
          files: [XFile(path, mimeType: mime)],
          subject: name,
        ),
      ),
    );
  }
}
