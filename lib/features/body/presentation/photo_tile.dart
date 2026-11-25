import 'dart:io';

import 'package:flutter/material.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../domain/photo_files.dart';
import '../domain/progress_photo.dart';

// A photo's thumbnail, or a placeholder when its file is gone (edge).
class PhotoImage extends StatelessWidget {
  const PhotoImage({
    required this.photo,
    required this.files,
    this.full = false,
    super.key,
  });

  final ProgressPhoto photo;
  final PhotoFiles files;
  // The full file only in the full-screen view (NFR-01).
  final bool full;

  @override
  Widget build(BuildContext context) {
    final name = full ? photo.fileName : photo.thumbName;
    if (!files.exists(name)) return const MissingPhoto();
    return Image.file(
      File(files.pathOf(name)),
      fit: full ? BoxFit.contain : BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      cacheWidth: full ? null : 360,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => const MissingPhoto(),
    );
  }
}

class MissingPhoto extends StatelessWidget {
  const MissingPhoto({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    return ColoredBox(
      color: c.surface,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(RfSpace.s4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.broken_image_outlined, color: c.textMuted),
              Text(
                AppLocalizations.of(context).photoMissing,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: t.label.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
