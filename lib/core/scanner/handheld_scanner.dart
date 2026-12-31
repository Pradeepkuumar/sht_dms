import 'dart:io';

import 'package:flutter/services.dart';

/// Codes read by the scan button of a handheld (Newland, Caribe, Honeywell, Urovo).
/// The Android side is HardwareScanner.kt. On a normal phone or iOS nothing is sent.
///
/// Usage in a scan screen:
///   initState: _handheld = HandheldScanner.codes.listen(_onHandheldCode);
///   dispose:   _handheld.cancel();
class HandheldScanner {
  HandheldScanner._();

  static const _events = EventChannel('dms/scanner/events');

  /// Not final only so that tests can send their own codes.
  static Stream<String> codes = Platform.isAndroid
      ? _events
          .receiveBroadcastStream()
          .map((value) => value.toString().trim())
          .where((code) => code.isNotEmpty)
      : const Stream<String>.empty();
}
