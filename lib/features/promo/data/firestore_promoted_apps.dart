import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/lifecycle/system_screens.dart';
import '../domain/promoted_app.dart';

/// The `apps` collection: anyone may read it, only the admins write
/// (firestore.rules). Firestore keeps the last copy for offline use.
@prod
@LazySingleton(as: PromotedApps)
class FirestorePromotedApps implements PromotedApps {
  @override
  Stream<List<PromotedApp>> watch() => FirebaseFirestore.instance
      .collection('apps')
      .snapshots()
      .map((s) => [for (final d in s.docs) PromotedApp.fromMap(d.id, d.data())])
      .transform(
        StreamTransformer.fromHandlers(
          handleError: (_, _, sink) => sink.add(const []),
        ),
      );

  @override
  Future<void> open(String link) async => SystemScreens.show(
    () => launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication),
  );
}

/// A list the test sets, and the links it opened.
@test
@LazySingleton(as: PromotedApps)
class FakePromotedApps implements PromotedApps {
  final _apps = StreamController<List<PromotedApp>>.broadcast();
  List<PromotedApp> _last = const [];
  final List<String> opened = [];

  set apps(List<PromotedApp> apps) => _apps.add(_last = apps);

  @override
  Stream<List<PromotedApp>> watch() async* {
    yield _last;
    yield* _apps.stream;
  }

  @override
  Future<void> open(String link) async => opened.add(link);
}
