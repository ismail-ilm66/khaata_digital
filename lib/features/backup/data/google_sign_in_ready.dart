import 'dart:io';

import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/config/app_config.dart';

Future<void>? _ready;

/// google_sign_in may be initialized only once per app run; Drive backups
/// and the feedback inbox (DECISIONS #184) both wait on this one call.
/// OAuth client ids come from `.env` via [AppConfig].
Future<void> googleSignInReady() => _ready ??= GoogleSignIn.instance.initialize(
  clientId: Platform.isIOS ? AppConfig.googleIosClientId : null,
  serverClientId: AppConfig.googleServerClientId.isEmpty
      ? null
      : AppConfig.googleServerClientId,
);
