import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/router.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../app/widgets/rf_button.dart';
import '../../../app/widgets/rf_segmented.dart';
import '../../../app/widgets/rf_tappable.dart';
import '../../../core/clock.dart';
import '../../../core/metrics/units.dart';
import '../../onboarding/data/providers.dart';
import '../data/providers.dart';
import '../domain/body_rules.dart';
import '../domain/body_snapshot.dart';
import '../domain/photo_files.dart';
import '../domain/photo_rules.dart';
import '../domain/progress_photo.dart';
import 'body_results.dart';
import 'photo_text.dart';
import 'photo_tile.dart';

// BOD-02 AC1, AC6–AC8, AC10, screen 20.
class PhotosScreen extends ConsumerStatefulWidget {
  const PhotosScreen({super.key});

  static const addKey = ValueKey('photos.add');
  static const leftKey = ValueKey('photos.left');
  static const rightKey = ValueKey('photos.right');
  static const statsKey = ValueKey('photos.stats');
  static ValueKey<String> thumbKey(String id) => ValueKey('photos.thumb.$id');

  @override
  ConsumerState<PhotosScreen> createState() => _PhotosScreenState();
}

class _PhotosScreenState extends ConsumerState<PhotosScreen> {
  var _pose = PhotoPose.front;
  // The user's own pair for a pose (AC7); the default otherwise (AC6).
  final _chosen = <PhotoPose, PhotoPair>{};
  // 0 = left, 1 = right: the side a thumbnail tap replaces.
  int? _selected;

  PhotoPair? _pair(List<ProgressPhoto> photos, PhotoFiles files) {
    final ids = {for (final p in photos) p.id};
    final mine = _chosen[_pose];
    // A deleted photo never stays in the pair.
    if (mine != null &&
        ids.contains(mine.left.id) &&
        (mine.right == null || ids.contains(mine.right!.id))) {
      return mine;
    }
    return defaultPair(_pose, photos, (p) => files.exists(p.thumbName));
  }

  void _tapThumb(ProgressPhoto p, PhotoPair? pair) {
    final side = _selected;
    if (side == null || pair == null) {
      context.push(Routes.photo(p.id));
      return;
    }
    final other = side == 0 ? pair.right : pair.left;
    // The photo already on the other side: nothing to change, never one photo.
    if (other?.id == p.id) {
      setState(() => _selected = null);
      return;
    }
    setState(() {
      _chosen[_pose] = other == null ? PhotoPair(p, null) : orderPair(p, other);
      _selected = null;
    });
  }

  // AC4: back on the saved photo's pose, with the default pair (it is the
  // latest there).
  Future<void> _add() async {
    final saved = await context.push<PhotoPose>(Routes.photoAdd);
    if (saved == null || !mounted) return;
    setState(() {
      _pose = saved;
      _chosen.remove(saved);
      _selected = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final all = ref.watch(progressPhotosProvider).value;
    final files = ref.watch(photoFilesProvider).value;

    final addButton = RfButton(
      key: PhotosScreen.addKey,
      label: l10n.photosAdd,
      size: RfButtonSize.md,
      onPressed: _add,
    );

    final Widget body;
    if (all == null || files == null) {
      body = const SizedBox.shrink();
    } else if (all.isEmpty) {
      body = ListView(
        padding: const EdgeInsets.all(RfSpace.s20),
        children: [
          Text(l10n.photosNone, style: t.body.copyWith(color: c.textSecondary)),
          const SizedBox(height: RfSpace.s12),
          Align(alignment: Alignment.centerLeft, child: addButton),
          const SizedBox(height: RfSpace.s24),
          const _PrivacyLine(),
        ],
      );
    } else {
      final ofThisPose = ofPose(all, _pose);
      final pair = _pair(all, files);
      body = ListView(
        padding: const EdgeInsets.fromLTRB(
          RfSpace.s20,
          RfSpace.s8,
          RfSpace.s20,
          RfSpace.s24,
        ),
        children: [
          RfSegmented<PhotoPose>(
            label: l10n.photosPoseLabel,
            options: poseOptions(l10n),
            selected: _pose,
            allowNone: false,
            onChanged: (p) => setState(() {
              _pose = p ?? _pose;
              _selected = null;
            }),
          ),
          const SizedBox(height: RfSpace.s16),
          if (pair == null)
            Text(
              l10n.photosNone,
              style: t.body.copyWith(color: c.textSecondary),
            )
          else ...[
            _ComparePair(
              pair: pair,
              files: files,
              selected: _selected,
              onSelect: (side) =>
                  setState(() => _selected = _selected == side ? null : side),
            ),
            if (_selected != null) ...[
              const SizedBox(height: RfSpace.s8),
              Text(
                l10n.photosPickHint,
                textAlign: TextAlign.center,
                style: t.label.copyWith(color: c.textSecondary),
              ),
            ],
            _Stats(pair: pair),
          ],
          const SizedBox(height: RfSpace.s20),
          if (ofThisPose.isNotEmpty) ...[
            Semantics(
              header: true,
              child: Text(
                l10n.photosAllOfPose(poseName(l10n, _pose)).toUpperCase(),
                style: t.overline.copyWith(color: c.textSecondary),
              ),
            ),
            const SizedBox(height: RfSpace.s8),
            _Grid(
              photos: ofThisPose,
              files: files,
              onTap: (p) => _tapThumb(p, pair),
            ),
            const SizedBox(height: RfSpace.s20),
          ],
          const _PrivacyLine(),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.photosTitle),
        actions: [
          if (all != null && all.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: RfSpace.s12),
              child: addButton,
            ),
        ],
      ),
      body: body,
    );
  }
}

class _ComparePair extends StatelessWidget {
  const _ComparePair({
    required this.pair,
    required this.files,
    required this.selected,
    required this.onSelect,
  });

  final PhotoPair pair;
  final PhotoFiles files;
  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);

    Widget side(int i, ProgressPhoto? p, Key key) {
      final on = selected == i;
      if (p == null) {
        return AspectRatio(
          aspectRatio: 3 / 4,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(RfRadius.lg),
              border: Border.all(color: c.border),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(RfSpace.s12),
                child: Text(
                  l10n.photosAddAnother,
                  textAlign: TextAlign.center,
                  style: t.label.copyWith(color: c.textSecondary),
                ),
              ),
            ),
          ),
        );
      }
      final label = l10n.photoCompareSide(
        i == 0 ? l10n.photoEarlier : l10n.photoLater,
        photoLabel(context, l10n, p),
      );
      return Semantics(
        button: true,
        selected: on,
        label: label,
        onTap: () => onSelect(i),
        excludeSemantics: true,
        child: RfTappable(
          key: key,
          radius: RfRadius.lg,
          onTap: () => onSelect(i),
          child: Column(
            children: [
              AspectRatio(
                aspectRatio: 3 / 4,
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(RfRadius.lg),
                    border: Border.all(
                      color: on ? c.actionInk : c.border,
                      width: on ? RfStroke.thick : RfStroke.thin,
                    ),
                  ),
                  child: PhotoImage(photo: p, files: files),
                ),
              ),
              const SizedBox(height: RfSpace.s4),
              Text(
                photoDate(context, p.date),
                style: t.labelStrong.copyWith(color: c.textPrimary),
              ),
              // Not colour alone (NFR-06).
              if (on)
                Text(
                  l10n.photosSelected,
                  style: t.label.copyWith(color: c.actionInk),
                ),
            ],
          ),
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: side(0, pair.left, PhotosScreen.leftKey)),
        const SizedBox(width: RfSpace.s12),
        Expanded(child: side(1, pair.right, PhotosScreen.rightKey)),
      ],
    );
  }
}

class _Stats extends ConsumerWidget {
  const _Stats({required this.pair});

  final PhotoPair pair;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final units = ref.watch(unitSystemProvider).value ?? UnitSystem.metric;
    final snapshots = ref.watch(bodySnapshotsProvider).value ?? const [];
    final profile = ref.watch(bodyProfileProvider).value;
    final today = ref.watch(todayProvider);
    double? fatOf(BodySnapshot s) =>
        resultsOf(s, profile, today)?[BodyMetric.bodyFat]?.valueOrNull;
    final stats = pairStats(pair, snapshots, fatOf);
    if (stats == null) return const SizedBox.shrink();

    String w(double? kg) => kg == null ? '—' : weightText(l10n, kg, units);
    String f(double? pct) => pct == null ? '—' : pctText(l10n, pct);
    final style = t.label.copyWith(
      color: c.textPrimary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Padding(
      key: PhotosScreen.statsKey,
      padding: const EdgeInsets.only(top: RfSpace.s12),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: RfSpace.s16,
        runSpacing: RfSpace.s4,
        children: [
          if (stats.hasWeight)
            Text(
              l10n.photosWeight(
                w(stats.left.weightKg),
                w(stats.right.weightKg),
              ),
              style: style,
            ),
          if (stats.hasFat)
            Text(
              l10n.photosBodyFat(
                f(stats.left.bodyFatPct),
                f(stats.right.bodyFatPct),
              ),
              style: style,
            ),
        ],
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.photos, required this.files, required this.onTap});

  final List<ProgressPhoto> photos;
  final PhotoFiles files;
  final ValueChanged<ProgressPhoto> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        const gap = RfSpace.s8;
        // Fewer, bigger tiles when text is large, so dates still fit.
        final columns = MediaQuery.textScalerOf(context).scale(1) > 1.5 ? 2 : 4;
        final width = (box.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final p in photos)
              SizedBox(
                width: width,
                child: Semantics(
                  button: true,
                  label: photoLabel(context, l10n, p),
                  onTap: () => onTap(p),
                  excludeSemantics: true,
                  child: RfTappable(
                    key: PhotosScreen.thumbKey(p.id),
                    radius: RfRadius.md,
                    onTap: () => onTap(p),
                    child: Column(
                      children: [
                        AspectRatio(
                          aspectRatio: 3 / 4,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(RfRadius.md),
                            child: PhotoImage(photo: p, files: files),
                          ),
                        ),
                        const SizedBox(height: RfSpace.s4),
                        Text(
                          photoDate(context, p.date),
                          style: t.label.copyWith(color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PrivacyLine extends StatelessWidget {
  const _PrivacyLine();

  @override
  Widget build(BuildContext context) {
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Icon(
            Icons.lock_outline,
            size: RfSize.iconSm,
            color: c.textSecondary,
          ),
        ),
        const SizedBox(width: RfSpace.s8),
        Expanded(
          child: Text(
            AppLocalizations.of(context).photosPrivate,
            style: t.label.copyWith(color: c.textSecondary),
          ),
        ),
      ],
    );
  }
}
