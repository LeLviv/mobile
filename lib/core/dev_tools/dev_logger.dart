import 'dart:collection';

import 'package:flutter/foundation.dart';

enum DevLogLevel { info, warning, error, network }

class DevLogEntry {
  const DevLogEntry({
    required this.timestamp,
    required this.level,
    required this.message,
    this.details,
  });

  final DateTime timestamp;
  final DevLogLevel level;
  final String message;
  final String? details;

  String get formattedTime {
    final h = timestamp.hour.toString().padLeft(2, '0');
    final m = timestamp.minute.toString().padLeft(2, '0');
    final s = timestamp.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  String toFormattedString() {
    final header = '[$formattedTime][${level.name.toUpperCase()}] $message';
    if (details == null || details!.isEmpty) return header;
    return '$header\n$details';
  }
}

/// In-memory ring-buffer logger for the dev flavor.
/// Excluded from prod binaries via compile-time `AppConfig.isDev` tree-shaking.
class DevLogger {
  DevLogger._();

  static final DevLogger instance = DevLogger._();

  static const int _maxEntries = 300;
  final Queue<DevLogEntry> _entries = Queue<DevLogEntry>();
  final ValueNotifier<int> version = ValueNotifier<int>(0);

  bool _installed = false;

  List<DevLogEntry> get entries => List.unmodifiable(_entries);

  /// Hooks into `debugPrint`, `FlutterError.onError`, and `PlatformDispatcher.onError`.
  void install() {
    if (_installed) return;
    _installed = true;

    final previousDebugPrint = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null && message.isNotEmpty) {
        log(message);
      }
      previousDebugPrint(message, wrapWidth: wrapWidth);
    };

    final previousFlutterError = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      log(
        'FlutterError: ${details.exceptionAsString()}',
        level: DevLogLevel.error,
        details: details.stack?.toString(),
      );
      previousFlutterError?.call(details);
    };

    final previousPlatformError = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      log(
        'Uncaught error: $error',
        level: DevLogLevel.error,
        details: stack.toString(),
      );
      return previousPlatformError?.call(error, stack) ?? false;
    };

    log('DevLogger initialized');
  }

  void log(
    String message, {
    DevLogLevel level = DevLogLevel.info,
    String? details,
  }) {
    if (_entries.length >= _maxEntries) {
      _entries.removeFirst();
    }
    _entries.add(
      DevLogEntry(
        timestamp: DateTime.now(),
        level: level,
        message: message,
        details: details,
      ),
    );
    version.value++;
  }

  void clear() {
    _entries.clear();
    version.value++;
  }

  String exportAll() =>
      _entries.map((entry) => entry.toFormattedString()).join('\n\n');
}
