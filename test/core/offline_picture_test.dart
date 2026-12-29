import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/telemetry/telemetry.dart';

/// A promoted app's icon that can't download offline isn't a crash
/// (Crashlytics, 1.1.2: SocketException for play-lh.googleusercontent.com).
void main() {
  FlutterErrorDetails details(
    Object e, {
    String library = 'image resource service',
  }) => FlutterErrorDetails(exception: e, library: library);

  test('a picture that cannot download offline is not reported', () {
    for (final e in <Object>[
      const SocketException('Network is unreachable'),
      const HttpException('Connection closed'),
      const HandshakeException('handshake'),
      TimeoutException('slow'),
    ]) {
      expect(
        FirebaseTelemetry.isOfflinePicture(details(e)),
        isTrue,
        reason: '$e',
      );
    }
  });

  test('anything else is still reported', () {
    // A broken link (the server answered 404) is ours to fix.
    expect(
      FirebaseTelemetry.isOfflinePicture(
        details(NetworkImageLoadException(statusCode: 404, uri: Uri())),
      ),
      isFalse,
    );
    // The same error from somewhere other than loading a picture.
    expect(
      FirebaseTelemetry.isOfflinePicture(
        details(const SocketException('x'), library: 'widgets library'),
      ),
      isFalse,
    );
    expect(
      FirebaseTelemetry.isOfflinePicture(details(StateError('bug'))),
      isFalse,
    );
  });
}
