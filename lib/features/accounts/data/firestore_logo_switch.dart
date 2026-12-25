import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

import '../domain/account_logos.dart';

/// `config/logos` → [AccountLogos.hidden]. Anyone may read it, only the
/// admins write (firestore.rules); Firestore keeps the last copy, so a
/// logo taken down stays down offline.
@prod
@LazySingleton(as: LogoSwitch)
class FirestoreLogoSwitch implements LogoSwitch {
  var _started = false;

  @override
  void start() {
    if (_started) return;
    _started = true;
    FirebaseFirestore.instance
        .doc('config/logos')
        .snapshots()
        .listen(
          (s) => AccountLogos.hidden.value = {
            ...?(s.data()?['hidden'] as List?)?.whereType<String>(),
          },
          onError: (Object _) {},
        );
  }
}

/// Logos as bundled: for tests, which set [AccountLogos.hidden] directly.
@test
@LazySingleton(as: LogoSwitch)
class FixedLogoSwitch implements LogoSwitch {
  @override
  void start() {}
}
