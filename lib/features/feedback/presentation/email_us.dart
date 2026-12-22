import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/di/injection.dart';
import '../../../core/lifecycle/system_screens.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/feedback.dart';
import '../../settings/data/diagnostics.dart';

/// An email to us with [message] (if any) above the short technical
/// report; with no mail app or no address set, the report is copied
/// instead. Contact us (About) and Send feedback's "Email us instead".
Future<void> emailUs(
  BuildContext context, {
  required String subject,
  String message = '',
}) async {
  final l = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final report = await getIt<Diagnostics>().report();
  final to = Diagnostics.supportEmail;
  if (to.isNotEmpty) {
    final mail = Uri(
      scheme: 'mailto',
      path: to,
      query: _query({'subject': subject, 'body': '$message\n\n---\n$report'}),
    );
    try {
      if (await SystemScreens.show(() => launchUrl(mail))) return;
    } catch (_) {
      // No mail app: fall through to copying.
    }
  }
  await Clipboard.setData(
    ClipboardData(text: message.isEmpty ? report : '$message\n\n$report'),
  );
  messenger.toast(l.diagnosticsCopied);
}

/// mailto wants %20, not "+", for spaces.
String _query(Map<String, String> params) => params.entries
    .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
    .join('&');
