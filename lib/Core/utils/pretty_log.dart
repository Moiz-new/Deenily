// 📁 lib/Core/utils/pretty_logger.dart
import 'package:flutter/foundation.dart';

/// A visually styled debug logger with box borders and emojis.
void prettyLog({
  required String title,
  List<String>? messages,
  String emoji = '🟢',
}) {
  const line = '───────────────────────────────────';

  debugPrint('');
  debugPrint('┌$line┐');
  debugPrint('│ $emoji $title');
  debugPrint('├$line┤');

  if (messages != null && messages.isNotEmpty) {
    for (final msg in messages) {
      debugPrint('│ $msg');
    }
  }

  debugPrint('└$line┘');
  debugPrint('');
}
