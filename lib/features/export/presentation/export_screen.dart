import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../app/widgets/rf_button.dart';
import '../data/providers.dart';
import '../domain/data_exporter.dart';

enum _Stage { making, sharing, shared, notShared, failed }

// SYN-03: makes the zip, then opens the share sheet (AC1). Leaving the
// screen cancels a running export (AC10).
class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  static const againKey = ValueKey('export.again');
  static const doneKey = ValueKey('export.done');

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  var _stage = _Stage.making;
  var _progress = 0.0;
  ExportCancel? _cancel;
  late final DataExporter _exporter = ref.read(dataExporterProvider);

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void dispose() {
    _cancel?.cancel();
    super.dispose();
  }

  void _set(_Stage s) {
    if (mounted) setState(() => _stage = s);
  }

  Future<void> _run() async {
    final cancel = _cancel = ExportCancel();
    setState(() {
      _stage = _Stage.making;
      _progress = 0;
    });
    final ExportFile file;
    try {
      file = await _exporter.export(
        onProgress: (p) {
          if (mounted && !cancel.isCancelled) setState(() => _progress = p);
        },
        cancel: cancel,
      );
    } on ExportCancelled {
      return;
    } on Object {
      return _set(_Stage.failed);
    }
    if (!mounted || cancel.isCancelled) return _exporter.discard(file);
    _set(_Stage.sharing);
    var outcome = ShareOutcome.dismissed;
    try {
      outcome = await ref.read(exportShareProvider).share(file);
    } on Object {
      // AC11: shown as not shared; nothing in the app changed.
    } finally {
      await _exporter.discard(file);
    }
    _set(outcome == ShareOutcome.shared ? _Stage.shared : _Stage.notShared);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    // NFR-06: read out in 10 % steps, not at every percent.
    final percent = (_progress * 10).floor() * 10;

    Widget text(String s, {bool strong = false}) => Padding(
      padding: const EdgeInsets.only(bottom: RfSpace.s12),
      child: Text(
        s,
        style: strong
            ? t.heading.copyWith(color: c.textPrimary)
            : t.body.copyWith(color: c.textSecondary),
      ),
    );

    final busy = _stage == _Stage.making || _stage == _Stage.sharing;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.exportTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(RfSpace.s16),
          children: [
            // NFR-06: progress and the outcome are read out as they change.
            Semantics(
              liveRegion: true,
              child: switch (_stage) {
                _Stage.making => text(l10n.exportMaking(percent), strong: true),
                _Stage.sharing => text(l10n.exportSharing, strong: true),
                _Stage.shared => text(l10n.exportShared, strong: true),
                _Stage.notShared => text(l10n.exportNotShared, strong: true),
                _Stage.failed => text(l10n.exportFailed, strong: true),
              },
            ),
            if (busy)
              Padding(
                padding: const EdgeInsets.only(bottom: RfSpace.s16),
                child: LinearProgressIndicator(
                  value: _stage == _Stage.making ? _progress : null,
                  semanticsLabel: l10n.exportTitle,
                ),
              ),
            text(l10n.exportContents),
            text(l10n.exportNoPhotos),
            const SizedBox(height: RfSpace.s8),
            if (_stage == _Stage.notShared || _stage == _Stage.failed) ...[
              RfButton(
                key: ExportScreen.againKey,
                label: l10n.exportAgain,
                onPressed: _run,
              ),
              const SizedBox(height: RfSpace.s12),
            ],
            RfButton(
              key: ExportScreen.doneKey,
              // Leaving while it runs cancels it (AC10).
              label: busy ? l10n.exportCancel : l10n.settingsDone,
              variant: busy || _stage != _Stage.shared
                  ? RfButtonVariant.secondary
                  : RfButtonVariant.primary,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
      ),
    );
  }
}
