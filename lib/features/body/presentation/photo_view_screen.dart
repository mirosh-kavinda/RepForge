import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/widgets/rf_button.dart';
import '../data/providers.dart';
import 'photo_text.dart';
import 'photo_tile.dart';

// BOD-02 AC9: one photo full screen, with Delete.
class PhotoViewScreen extends ConsumerWidget {
  const PhotoViewScreen({required this.id, super.key});

  final String id;

  static const deleteKey = ValueKey('photoView.delete');
  static const confirmKey = ValueKey('photoView.confirm');

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final photo = ref
        .read(progressPhotosProvider)
        .value
        ?.where((p) => p.id == id)
        .firstOrNull;
    if (photo == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.photoDeleteTitle),
        content: Text(l10n.photoDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.photoDeleteCancel),
          ),
          TextButton(
            key: confirmKey,
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.photoDelete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await (await ref.read(photoRepositoryProvider.future)).delete(photo);
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final files = ref.watch(photoFilesProvider).value;
    final photo = ref
        .watch(progressPhotosProvider)
        .value
        ?.where((p) => p.id == id)
        .firstOrNull;
    if (photo == null || files == null) {
      return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${poseName(l10n, photo.pose)} · ${photoDate(context, photo.date)}',
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Semantics(
              image: true,
              label: photoLabel(context, l10n, photo),
              child: PhotoImage(photo: photo, files: files, full: true),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(RfSpace.s20),
            child: SizedBox(
              width: double.infinity,
              child: RfButton(
                key: deleteKey,
                label: l10n.photoDelete,
                variant: RfButtonVariant.secondary,
                onPressed: () => _delete(context, ref),
              ),
            ),
          ),
          SizedBox(height: MediaQuery.paddingOf(context).bottom),
        ],
      ),
    );
  }
}
