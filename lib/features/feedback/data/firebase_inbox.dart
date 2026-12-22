import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:injectable/injectable.dart';

import '../../../core/lifecycle/system_screens.dart';
import '../../backup/data/google_sign_in_ready.dart';
import '../domain/feedback.dart';

/// The feedback inbox (DECISIONS #184): Google sign-in (the same as Drive
/// backups) turned into a Firebase sign-in, so firestore.rules can let
/// only the admins' verified emails read. Firebase remembers the sign-in.
@prod
@LazySingleton(as: FeedbackInbox)
class FirebaseFeedbackInbox implements FeedbackInbox {
  FirebaseAuth get _auth => FirebaseAuth.instance;
  CollectionReference<Map<String, dynamic>> get _feedback =>
      FirebaseFirestore.instance.collection('feedback');

  @override
  String? get signedInAs => _auth.currentUser?.email;

  @override
  Future<String?> signIn() async {
    await googleSignInReady();
    final GoogleSignInAccount account;
    try {
      account = await SystemScreens.show(GoogleSignIn.instance.authenticate);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
    final token = account.authentication.idToken;
    if (token == null) throw StateError('Google gave no ID token');
    final signedIn = await _auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: token),
    );
    return signedIn.user?.email;
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Stream<List<FeedbackItem>> watch() => _feedback
      .orderBy('createdAt', descending: true)
      .limit(500)
      .snapshots()
      .map((s) => [for (final d in s.docs) _item(d.id, d.data())])
      .handleError(
        (Object e) => throw const NotAnAdmin(),
        test: (e) => e is FirebaseException && e.code == 'permission-denied',
      );

  @override
  Future<void> setDone(String id, {required bool done}) =>
      _feedback.doc(id).update({'done': done});

  @override
  Future<void> delete(String id) => _feedback.doc(id).delete();

  static FeedbackItem _item(String id, Map<String, dynamic> d) {
    String text(String key) => d[key] is String ? d[key] as String : '';
    return FeedbackItem(
      id: id,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
      done: d['done'] == true,
      message: FeedbackMessage(
        kind: FeedbackKind.values.asNameMap()[d['kind']] ?? FeedbackKind.other,
        text: text('text'),
        contact: text('contact'),
        appVersion: text('appVersion'),
        system: text('system'),
        language: text('language'),
        country: text('country'),
      ),
    );
  }
}

/// An inbox in memory, signed in as an admin: for tests.
@test
@LazySingleton(as: FeedbackInbox)
class MemoryFeedbackInbox implements FeedbackInbox {
  final _items = <FeedbackItem>[];
  final _changes = StreamController<List<FeedbackItem>>.broadcast();

  @override
  String? signedInAs;

  /// Set to make [watch] refuse, as for a non-admin.
  bool admin = true;

  void add(FeedbackItem item) {
    _items.insert(0, item);
    _changes.add(List.of(_items));
  }

  @override
  Future<String?> signIn() async => signedInAs = 'admin@example.com';

  @override
  Future<void> signOut() async => signedInAs = null;

  @override
  Stream<List<FeedbackItem>> watch() async* {
    if (!admin) throw const NotAnAdmin();
    yield List.of(_items);
    yield* _changes.stream;
  }

  @override
  Future<void> setDone(String id, {required bool done}) async {
    final i = _items.indexWhere((x) => x.id == id);
    _items[i] = FeedbackItem(
      id: id,
      message: _items[i].message,
      createdAt: _items[i].createdAt,
      done: done,
    );
    _changes.add(List.of(_items));
  }

  @override
  Future<void> delete(String id) async {
    _items.removeWhere((x) => x.id == id);
    _changes.add(List.of(_items));
  }
}
