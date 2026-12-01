import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Lightweight offline sharing & mailto launcher helper using Android's native
/// Intents via MethodChannel, avoiding heavy transitive native dependencies.
abstract final class ShareService {
  static const MethodChannel _channel = MethodChannel(
    'com.vaidya.clinical/share',
  );

  static Future<bool> shareText(String text, {String? subject}) async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      await Clipboard.setData(ClipboardData(text: text));
      return false;
    }
    try {
      await _channel.invokeMethod<void>('shareText', <String, dynamic>{
        'text': text,
        'subject': subject ?? 'VAIDYA Clinical Calculation',
      });
      return true;
    } on MissingPluginException {
      await Clipboard.setData(ClipboardData(text: text));
      return false;
    }
  }

  /// Launches the device's email client pre-filled to [to].
  /// Returns `true` if an email client was launched, or `false` if unavailable
  /// (falling back to copying the message to clipboard).
  static Future<bool> sendEmail({
    required String to,
    required String subject,
    required String body,
  }) async {
    final fallbackText = 'To: $to\nSubject: $subject\n\n$body';
    if (defaultTargetPlatform != TargetPlatform.android) {
      await Clipboard.setData(ClipboardData(text: fallbackText));
      return false;
    }
    try {
      final launched = await _channel.invokeMethod<bool>(
        'sendEmail',
        <String, dynamic>{
          'to': to,
          'subject': subject,
          'body': body,
        },
      );
      if (launched == true) return true;
      await Clipboard.setData(ClipboardData(text: fallbackText));
      return false;
    } on MissingPluginException {
      await Clipboard.setData(ClipboardData(text: fallbackText));
      return false;
    }
  }
}
