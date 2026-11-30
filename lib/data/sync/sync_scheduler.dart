import 'dart:async';

import 'remote_store.dart';
import 'sync_engine.dart';

// Who may back up: a signed-in account with a verified email (AC6, AC8).
typedef SyncUser = ({String uid, bool canBackUp});

// SYN-01 AC1, AC2, AC4, AC10: when to push and pull. Never blocks the UI;
// every trigger only starts a run.
class SyncScheduler {
  SyncScheduler({
    required SyncRunner engine,
    required Stream<SyncUser?> users,
    required Stream<int> waiting,
    required Stream<bool> online,
    required Stream<void> resumes,
    required Future<bool> Function() bodyBackup,
    Future<bool> Function() accountExists = _exists,
    this.debounce = const Duration(seconds: 5),
    this.pullEvery = const Duration(hours: 6),
    this.firstRetry = const Duration(seconds: 30),
    this.maxRetry = const Duration(hours: 1),
  }) : _engine = engine,
       _bodyBackup = bodyBackup,
       _accountExists = accountExists {
    _subs = [
      users.listen(_onUser),
      waiting.listen((n) {
        if (n > 0) _soon();
      }),
      online.listen((on) {
        _online = on;
        if (on) _run(pull: false);
      }),
      resumes.listen((_) => _run(pull: true)),
    ];
  }

  final SyncRunner _engine;
  final Future<bool> Function() _bodyBackup;
  final Future<bool> Function() _accountExists;

  static Future<bool> _exists() async => true;

  final Duration debounce;
  final Duration pullEvery;
  final Duration firstRetry;
  final Duration maxRetry;

  late final List<StreamSubscription<Object?>> _subs;
  String? _uid;
  SyncUser? _lastUser;
  bool _seenUser = false;
  bool _stopped = false;
  bool _online = true;
  Timer? _debounce;
  Timer? _retry;
  Timer? _periodic;
  late Duration _backoff = firstRetry;
  Future<void>? _running;
  bool _again = false;
  bool _againPull = false;

  // Checking the account refreshes its token, which reports the user again:
  // acting on that report would start the next run, and so on forever.
  void _onUser(SyncUser? u) {
    if (_seenUser && u == _lastUser) return;
    _seenUser = true;
    _lastUser = u;
    _uid = u != null && u.canBackUp ? u.uid : null;
    _periodic?.cancel();
    if (_uid == null) {
      _retry?.cancel();
      _engine.recordError(u == null ? SyncErrorKind.signedOut : null);
      return;
    }
    _periodic = Timer.periodic(pullEvery, (_) => _run(pull: true));
    _run(pull: true);
  }

  void _soon() {
    _debounce?.cancel();
    _debounce = Timer(debounce, () => _run(pull: false));
  }

  // AC9: Back up now; also resets the wait after failures.
  Future<void> backUpNow() {
    _backoff = firstRetry;
    _retry?.cancel();
    return _run(pull: true);
  }

  // DEL-01 AC6: makes the running backup stale and waits for it, so nothing
  // it sent lands afterwards.
  Future<void> stop() async {
    _stopped = true;
    _debounce?.cancel();
    while (_running != null) {
      await _running;
    }
    _retry?.cancel();
  }

  void resume() => _stopped = false;

  Future<void> _run({required bool pull}) {
    if (_running != null) {
      _again = true;
      _againPull = _againPull || pull;
      return _running!;
    }
    return _running = _attempt(pull: pull).whenComplete(() {
      _running = null;
      if (_again) {
        final p = _againPull;
        _again = _againPull = false;
        _run(pull: p);
      }
    });
  }

  Future<void> _attempt({required bool pull}) async {
    final uid = _uid;
    if (uid == null || _stopped) return;
    if (!_online) {
      await _engine.recordError(SyncErrorKind.offline);
      return;
    }
    // Edge: signed out or switched account mid-run: stop writing.
    bool current() => _uid == uid && !_stopped;
    SyncErrorKind? pullFailed;
    try {
      // DEL-01 edge: deleted from another phone. This one's token still works
      // for up to an hour and must not bring the documents back.
      if (!await _accountExists()) {
        if (current()) await _engine.recordError(SyncErrorKind.signedOut);
        return;
      }
      if (!current()) return;
      // A failed pull never holds up the backup (push still runs).
      if (pull) {
        try {
          await _engine.pull(uid, current: current);
        } on SyncFailure catch (e) {
          pullFailed = e.kind;
        } on Object {
          pullFailed = SyncErrorKind.server;
        }
      }
      await _engine.push(uid, withBody: await _bodyBackup(), current: current);
      if (pullFailed != null) {
        await _failed(pullFailed);
        return;
      }
      _backoff = firstRetry;
      _retry?.cancel();
    } on SyncFailure catch (e) {
      await _failed(e.kind);
    } on Object {
      await _failed(SyncErrorKind.server);
    }
  }

  Future<void> _failed(SyncErrorKind kind) async {
    await _engine.recordError(kind);
    _retry?.cancel();
    _retry = Timer(_backoff, () => _run(pull: true));
    final next = _backoff * 2;
    _backoff = next > maxRetry ? maxRetry : next;
  }

  void dispose() {
    for (final s in _subs) {
      s.cancel().ignore();
    }
    _debounce?.cancel();
    _retry?.cancel();
    _periodic?.cancel();
  }
}
