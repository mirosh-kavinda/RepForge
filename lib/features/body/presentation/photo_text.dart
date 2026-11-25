import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../domain/progress_photo.dart';

String poseName(AppLocalizations l10n, PhotoPose p) => switch (p) {
  PhotoPose.front => l10n.photosPoseFront,
  PhotoPose.side => l10n.photosPoseSide,
  PhotoPose.back => l10n.photosPoseBack,
};

Map<PhotoPose, String> poseOptions(AppLocalizations l10n) => {
  for (final p in PhotoPose.values) p: poseName(l10n, p),
};

// "Nov 21"; the year only when it isn't this one.
String photoDate(BuildContext context, DateTime d, {DateTime? today}) {
  final locale = Localizations.localeOf(context).toString();
  final now = today ?? DateTime.now();
  return (d.year == now.year
          ? DateFormat.MMMd(locale)
          : DateFormat.yMMMd(locale))
      .format(d);
}

// AC: every photo has a label with pose and date (NFR-06).
String photoLabel(
  BuildContext context,
  AppLocalizations l10n,
  ProgressPhoto p,
) => l10n.photoLabel(
  poseName(l10n, p.pose),
  DateFormat.MMMMd(Localizations.localeOf(context).toString()).format(p.date),
);
