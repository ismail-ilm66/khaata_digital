import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Source with `//` comments removed, so docs may mention banned words.
String _code(File f) => f
    .readAsLinesSync()
    .map((l) => l.replaceFirst(RegExp(r'//.*$'), ''))
    .join('\n');

/// Enforces the spec's standing rules mechanically, so they can't regress.
void main() {
  Iterable<File> dartFiles(String dir) => Directory(dir)
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'));

  test('no `double` in money, dates, database, data or domain code', () {
    // Reviewed exceptions, each with its reason.
    const allowed = {
      // Excel stores numeric cells as IEEE-754 doubles; the reader turns
      // each into its shortest exact decimal text at once, and money is
      // then parsed from that text into integer paisa.
      'lib/features/import_export/data/xls_reader.dart',
    };
    final dirs = [
      'lib/core/money',
      'lib/core/dates',
      'lib/core/db',
      ...Directory('lib/features')
          .listSync()
          .whereType<Directory>()
          .expand((f) => ['${f.path}/data', '${f.path}/domain'])
          .where((d) => Directory(d).existsSync()),
    ];
    final offenders = [
      for (final dir in dirs)
        for (final file in dartFiles(dir))
          if (!allowed.contains(file.path) &&
              RegExp(r'\bdouble\b').hasMatch(_code(file)))
            file.path,
    ];
    expect(offenders, isEmpty, reason: 'Money is integer minor units only');
  });

  test('no network, analytics or ads packages outside their homes', () {
    // Usage and crash reports go through one wrapper (DECISIONS #153), the
    // update check through another (#154);
    // Google Drive is the backup's. Ads never.
    const banned = [
      'package:http/',
      'package:dio/',
      'package:firebase',
      'analytics',
      'google_mobile_ads',
      'sentry',
    ];
    const telemetry = [
      'lib/core/telemetry/',
      'lib/core/update/',
      // Send feedback and the team's inbox (#182, #184).
      'lib/features/feedback/data/',
      'lib/main.dart',
      'lib/firebase_options.dart',
      // Firebase setup shared by the app and the background isolate:
      // App Check (#197).
      'lib/core/firebase/',
    ];
    final offenders = [
      for (final file in dartFiles('lib'))
        if (!file.path.contains('/features/backup/') &&
            !telemetry.any(file.path.startsWith))
          for (final b in banned)
            if (file.readAsStringSync().contains("import '$b") ||
                file.readAsStringSync().contains('import "$b'))
              '${file.path} → $b',
    ];
    expect(offenders, isEmpty);
  });

  test('icons come only from the AppIcons registry', () {
    // One icon language app-wide: no direct Material icons or icon-font
    // imports outside the registry.
    const registry = 'lib/core/widgets/app_icons.dart';
    final offenders = [
      for (final file in dartFiles('lib'))
        if (!file.path.endsWith(registry) &&
            (RegExp(r'\bIcons\.').hasMatch(_code(file)) ||
                _code(file).contains('package:phosphor_flutter')))
          file.path,
    ];
    expect(offenders, isEmpty);
  });

  test('calendar arithmetic lives only in core/dates', () {
    // Building month boundaries by hand (`DateTime(y, m + 1, …)`) anywhere
    // else bypasses the custom month-start setting (BudgetCycle) or the
    // month-end clamping (RecurrenceSchedule).
    final pattern = RegExp(r'DateTime\([^)]*\.month\s*[+-]\s*1');
    final offenders = [
      for (final file in dartFiles('lib'))
        if (!file.path.contains('lib/core/dates/') &&
            pattern.hasMatch(file.readAsStringSync()))
          file.path,
    ];
    expect(offenders, isEmpty);
  });
}
