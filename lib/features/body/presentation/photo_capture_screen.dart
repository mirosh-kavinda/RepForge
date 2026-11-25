import 'dart:io';
import 'dart:typed_data';

import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../app/widgets/rf_button.dart';
import '../../../app/widgets/rf_segmented.dart';
import '../data/photo_camera.dart';
import '../data/providers.dart';
import '../domain/photo_files.dart';
import '../domain/photo_rules.dart';
import '../domain/progress_photo.dart';
import 'photo_text.dart';

const ghostOpacity = 0.35;

enum _Phase { opening, live, denied, unavailable, review }

// BOD-02 AC2–AC5, screen 25.
class PhotoCaptureScreen extends ConsumerStatefulWidget {
  const PhotoCaptureScreen({super.key});

  static const shutterKey = ValueKey('capture.shutter');
  static const switchKey = ValueKey('capture.switch');
  static const closeKey = ValueKey('capture.close');
  static const ghostKey = ValueKey('capture.ghost');
  static const ghostToggleKey = ValueKey('capture.ghostToggle');
  static const retakeKey = ValueKey('capture.retake');
  static const saveKey = ValueKey('capture.save');
  static const settingsKey = ValueKey('capture.settings');
  static const retryKey = ValueKey('capture.retry');

  @override
  ConsumerState<PhotoCaptureScreen> createState() => _PhotoCaptureScreenState();
}

class _PhotoCaptureScreenState extends ConsumerState<PhotoCaptureScreen>
    with WidgetsBindingObserver {
  late final PhotoCamera _camera = ref.read(photoCameraFactoryProvider)();
  var _phase = _Phase.opening;
  var _lenses = const <CameraLens>[];
  var _lens = CameraLens.back;
  PhotoPose? _pose;
  Uint8List? _shot;
  var _saving = false;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _camera.close();
    super.dispose();
  }

  // The camera is released while the app is away and opened again on return,
  // which is also when a permission granted in settings takes effect (AC5).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      if (_phase == _Phase.live) {
        // Never show a preview of a closed camera.
        setState(() => _phase = _Phase.opening);
        _camera.close();
      }
    } else if (state == AppLifecycleState.resumed &&
        _phase != _Phase.review &&
        !_busy) {
      _open();
    }
  }

  Future<void> _start() async {
    final repo = await ref.read(photoRepositoryProvider.future);
    final pose = await repo.lastPose();
    if (!mounted) return;
    setState(() => _pose ??= pose);
    await _open();
  }

  Future<void> _open() async {
    _busy = true;
    if (mounted) setState(() => _phase = _Phase.opening);
    try {
      if (_lenses.isEmpty) {
        _lenses = await _camera.lenses();
        if (_lenses.isEmpty) throw const CameraUnavailable();
        if (!_lenses.contains(_lens)) _lens = _lenses.first;
      }
      await _camera.open(_lens);
      if (mounted) setState(() => _phase = _Phase.live);
    } on CameraDenied {
      if (mounted) setState(() => _phase = _Phase.denied);
    } catch (_) {
      if (mounted) setState(() => _phase = _Phase.unavailable);
    } finally {
      _busy = false;
    }
  }

  Future<void> _switch() async {
    _lens = _lens == CameraLens.back ? CameraLens.front : CameraLens.back;
    await _open();
  }

  Future<void> _shoot() async {
    if (_busy) return;
    _busy = true;
    try {
      final bytes = await _camera.capture();
      if (mounted) {
        setState(() {
          _shot = bytes;
          _phase = _Phase.review;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _phase = _Phase.unavailable);
    } finally {
      _busy = false;
    }
  }

  void _retake() => setState(() {
    _shot = null;
    _phase = _Phase.live;
  });

  Future<void> _save() async {
    final shot = _shot;
    final pose = _pose;
    if (shot == null || pose == null) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await (await ref.read(photoRepositoryProvider.future)).add(pose, shot);
      // Screen 20 switches to this pose so the new photo shows (AC4).
      if (mounted) context.pop(pose);
    } on NoSpaceFailure {
      messenger.showSnackBar(SnackBar(content: Text(l10n.captureNoSpace)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.captureSaveFailed)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final pose = _pose ?? PhotoPose.front;
    final photos = ref.watch(progressPhotosProvider).value ?? const [];
    final files = ref.watch(photoFilesProvider).value;
    final ghostOn = ref.watch(photoGhostOnProvider).value ?? true;
    final ghost = files == null
        ? null
        : ghostFor(pose, photos, (p) => files.exists(p.fileName));

    final Widget stage = switch (_phase) {
      _Phase.review => Semantics(
        image: true,
        label:
            '${l10n.captureReview}, ${l10n.captureTitle(poseName(l10n, pose))}',
        child: Image.memory(
          _shot!,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
      _Phase.live => Center(
        child: _camera.preview(
          overlay: ghost != null && ghostOn && files != null
              ? _Ghost(
                  key: PhotoCaptureScreen.ghostKey,
                  path: files.pathOf(ghost.fileName),
                  mirrored: _lens == CameraLens.front,
                )
              : null,
        ),
      ),
      _Phase.denied => _Message(
        text: l10n.captureDenied,
        action: RfButton(
          key: PhotoCaptureScreen.settingsKey,
          label: l10n.captureOpenSettings,
          onPressed: AppSettings.openAppSettings,
        ),
      ),
      _Phase.unavailable => _Message(
        text: l10n.captureUnavailable,
        action: RfButton(
          key: PhotoCaptureScreen.retryKey,
          label: l10n.captureTryAgain,
          variant: RfButtonVariant.secondary,
          onPressed: _open,
        ),
      ),
      _Phase.opening => const Center(child: CircularProgressIndicator()),
    };

    final controls = _phase == _Phase.review
        ? Row(
            children: [
              Expanded(
                child: RfButton(
                  key: PhotoCaptureScreen.retakeKey,
                  label: l10n.captureRetake,
                  variant: RfButtonVariant.secondary,
                  onPressed: _saving ? null : _retake,
                ),
              ),
              const SizedBox(width: RfSpace.s12),
              Expanded(
                child: RfButton(
                  key: PhotoCaptureScreen.saveKey,
                  label: l10n.captureSave,
                  loading: _saving,
                  onPressed: _saving ? null : _save,
                ),
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RfSegmented<PhotoPose>(
                label: l10n.photosPoseLabel,
                options: poseOptions(l10n),
                selected: pose,
                allowNone: false,
                onChanged: (p) => setState(() => _pose = p ?? pose),
              ),
              const SizedBox(height: RfSpace.s16),
              Row(
                children: [
                  const SizedBox(width: _roundSide),
                  const Spacer(),
                  _Shutter(
                    label: l10n.captureShutter,
                    onTap: _phase == _Phase.live ? _shoot : null,
                  ),
                  const Spacer(),
                  if (_lenses.length > 1)
                    _RoundButton(
                      key: PhotoCaptureScreen.switchKey,
                      icon: Icons.cameraswitch_outlined,
                      label: l10n.captureSwitch,
                      onTap: _phase == _Phase.live ? _switch : null,
                    )
                  else
                    const SizedBox(width: _roundSide),
                ],
              ),
              if (ghost != null) ...[
                const SizedBox(height: RfSpace.s8),
                MergeSemantics(
                  child: SwitchListTile(
                    key: PhotoCaptureScreen.ghostToggleKey,
                    contentPadding: EdgeInsets.zero,
                    value: ghostOn,
                    title: Text(
                      l10n.captureGhost(photoDate(context, ghost.date)),
                      style: t.label.copyWith(color: c.textSecondary),
                    ),
                    onChanged: (on) async => (await ref.read(
                      photoRepositoryProvider.future,
                    )).setGhostOn(on),
                  ),
                ),
              ],
            ],
          );

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                RfSpace.s20,
                RfSpace.s8,
                RfSpace.s20,
                RfSpace.s8,
              ),
              child: Row(
                children: [
                  _RoundButton(
                    key: PhotoCaptureScreen.closeKey,
                    icon: Icons.close,
                    label: l10n.captureClose,
                    onTap: () => context.pop(),
                  ),
                  const SizedBox(width: RfSpace.s12),
                  Expanded(
                    child: Column(
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.captureTitle(poseName(l10n, pose)),
                            textAlign: TextAlign.center,
                            style: t.labelStrong.copyWith(color: c.textPrimary),
                          ),
                        ),
                        Text(
                          ghost != null && ghostOn
                              ? l10n.captureLineUp
                              : l10n.captureTip,
                          textAlign: TextAlign.center,
                          style: t.label.copyWith(color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: RfSpace.s12 + _roundSide),
                ],
              ),
            ),
            Expanded(child: stage),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                RfSpace.s20,
                RfSpace.s16,
                RfSpace.s20,
                RfSpace.s24,
              ),
              child: controls,
            ),
          ],
        ),
      ),
    );
  }
}

const _roundSide = 52.0;

class _Ghost extends StatelessWidget {
  const _Ghost({required this.path, required this.mirrored, super.key});

  final String path;
  // The front lens previews mirrored but saves unmirrored.
  final bool mirrored;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: Opacity(
        opacity: ghostOpacity,
        child: Transform.flip(
          flipX: mirrored,
          child: Image.file(
            File(path),
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            cacheWidth: 1080,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      ),
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message({required this.text, required this.action});

  final String text;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(RfSpace.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: t.body.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: RfSpace.s16),
            action,
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = RfColors.of(context);
    return SizedBox.square(
      dimension: _roundSide,
      child: IconButton(
        tooltip: label,
        onPressed: onTap,
        style: IconButton.styleFrom(backgroundColor: c.surface),
        icon: Icon(icon, color: c.textPrimary),
      ),
    );
  }
}

class _Shutter extends StatelessWidget {
  const _Shutter({required this.label, required this.onTap});

  static const _outer = 76.0;
  static const _inner = 60.0;

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = RfColors.of(context);
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        key: PhotoCaptureScreen.shutterKey,
        onTap: onTap,
        child: Container(
          width: _outer,
          height: _outer,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: c.textPrimary, width: RfStroke.thick * 2),
          ),
          child: Container(
            width: _inner,
            height: _inner,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: onTap == null ? c.border : c.actionFill,
            ),
          ),
        ),
      ),
    );
  }
}
