import 'package:flutter/foundation.dart';

// What a report says about an error. Messages are left out: they can hold
// body data, e.g. a database error's parameters (NFR-09 AC2).
class ReportedError {
  ReportedError(Object error, {this.fatal = true})
    : _type = '${error.runtimeType}';

  final String _type;

  // Framework errors (layout, build) leave the app running.
  final bool fatal;

  @override
  String toString() => _type;
}

typedef SendReport = Future<void> Function(ReportedError e, StackTrace? stack);

class CrashReporter {
  CrashReporter._();

  static final instance = CrashReporter._();

  static const _maxHeld = 10;

  final _held = <(ReportedError, StackTrace?)>[];
  SendReport? _send;
  bool _decided = false;

  void install() {
    final present = FlutterError.onError;
    FlutterError.onError = (details) {
      present?.call(details);
      // A picture that can't load offline isn't a crash.
      if (details.silent || details.library == 'image resource service') return;
      _report(details.exception, details.stack, fatal: false);
    };
    final previous = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (error, stack) {
      _report(error, stack);
      return previous?.call(error, stack) ?? false;
    };
  }

  // Null [send]: off; held errors are dropped.
  void decide(SendReport? send) {
    _send = send;
    _decided = true;
    final held = [..._held];
    _held.clear();
    for (final (e, stack) in held) {
      _deliver(e, stack);
    }
  }

  void _report(Object error, StackTrace? stack, {bool fatal = true}) {
    final e = ReportedError(error, fatal: fatal);
    if (_decided) {
      _deliver(e, stack);
    } else if (_held.length < _maxHeld) {
      _held.add((e, stack));
    }
  }

  // A report that fails must not become a new uncaught error.
  Future<void> _deliver(ReportedError e, StackTrace? stack) async {
    try {
      await _send?.call(e, stack);
    } on Object {
      return;
    }
  }
}
