import 'package:drift/remote.dart' show DriftRemoteException;
import 'package:drift/native.dart' show SqliteException;

/// The SQLite error behind [error], if there is one. In the app the
/// database runs in a background isolate (`shareAcrossIsolates`), so its
/// errors arrive wrapped in [DriftRemoteException]; tests open it in place
/// and see the [SqliteException] itself. Checks must handle both.
SqliteException? sqliteCause(Object error) => switch (error) {
  final SqliteException e => e,
  final DriftRemoteException e => sqliteCause(e.remoteCause),
  _ => null,
};
