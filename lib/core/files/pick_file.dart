import 'package:flutter/material.dart';

import '../di/injection.dart';
import '../telemetry/telemetry.dart';
import '../theme/context_x.dart';
import '../widgets/feedback.dart';
import 'file_gateway.dart';

/// The system "open" dialog for Import and Restore: null when cancelled,
/// and when the file can't be read, with a note saying what to do instead
/// of a crash (#224).
Future<PickedFile?> pickFile(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = context.l10n.fileNotOpened;
  try {
    return await getIt<FileGateway>().pick();
  } on FileNotOpened catch (e) {
    getIt<Telemetry>().event('file_not_opened', {'code': e.code});
    messenger.toast(message);
    return null;
  }
}
