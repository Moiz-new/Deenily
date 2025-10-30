import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

/// Utility class for logging throughout the application
class LoggerUtil {
  /// Log info level message
  static void info(String message, {String tag = 'App'}) {
    if (kDebugMode) {
      print('┌─────────────────────────────────────────────────');
      print('│ ${DateTime.now().toString()}');
      print('├┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄');
      print('│ 💡 [$tag] $message');
      print('└─────────────────────────────────────────────────');
    }
  }

  /// Log debug level message
  static void debug(String message, {String tag = 'App'}) {
    if (kDebugMode) {
      print('┌─────────────────────────────────────────────────');
      print('│ ${DateTime.now().toString()}');
      print('├┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄');
      print('│ 🐛 [$tag] $message');
      print('└─────────────────────────────────────────────────');
    }
  }

  /// Log warning level message
  static void warning(String message, {String tag = 'App'}) {
    if (kDebugMode) {
      print('┌─────────────────────────────────────────────────');
      print('│ ${DateTime.now().toString()}');
      print('├┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄');
      print('│ ⚠️ [$tag] $message');
      print('└─────────────────────────────────────────────────');
    }
  }

  /// Log error level message
  static void error(String message, {
    String tag = 'App',
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (kDebugMode) {
      print('┌─────────────────────────────────────────────────');
      print('│ ${DateTime.now().toString()}');
      print('├┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄');
      print('│ ❌ [$tag] $message');
      if (error != null) {
        print('│ Error: $error');
      }
      if (stackTrace != null) {
        print('│ StackTrace: $stackTrace');
      }
      print('└─────────────────────────────────────────────────');
    }
  }

  /// Show a success toast message
  static void showSuccessToast(String message) {
    Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 2,
        backgroundColor: Colors.green,
        textColor: Colors.white,
        fontSize: 16.0
    );
  }

  /// Show an error toast message
  static void showErrorToast(String message) {
    Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 3,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0
    );
  }

  /// Show an info toast message
  static void showInfoToast(String message) {
    Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 2,
        backgroundColor: Colors.blue,
        textColor: Colors.white,
        fontSize: 16.0
    );
  }
}