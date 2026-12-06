import 'package:drift/remote.dart' show DriftRemoteException;
import 'package:drift/native.dart' show SqliteException;

/// SQLite's extended result code behind [error] (2067: a UNIQUE index),
/// if it is a SQLite error. In the app the database runs in a background
/// isolate (`shareAcrossIsolates`), so its errors arrive wrapped in
/// [DriftRemoteException]: holding the [SqliteException] itself or, when
/// the app connected to a database another engine opened (the background
/// job's), only its text (DECISIONS #173). Tests open it in place and see
/// the [SqliteException]. Checks must handle all three.
int? sqliteCode(Object error) => switch (error) {
  final SqliteException e => e.extendedResultCode,
  final DriftRemoteException e => sqliteCode(e.remoteCause),
  final String text => int.tryParse(_code.firstMatch(text)?.group(1) ?? ''),
  _ => null,
};

/// "2067 UNIQUE constraint failed: people.name" for [error]: the rule it
/// broke, never the statement or its values (they can hold the user's
/// data). Null when it isn't a SQLite error.
String? sqliteReason(Object error) => switch (error) {
  final SqliteException e => '${e.extendedResultCode} ${e.message}',
  final DriftRemoteException e => sqliteReason(e.remoteCause),
  // "SqliteException(2067): while selecting…, UNIQUE constraint failed:
  // people.name, …" then the statement and its values on later lines.
  final String text => switch (_code.firstMatch(text)) {
    final m? =>
      '${m.group(1)} '
          '${text.split('\n').first.substring(m.end).replaceFirst(RegExp(r'^:\s*'), '')}',
    null => null,
  },
  _ => null,
};

final _code = RegExp(r'^SqliteException\((\d+)\)');
