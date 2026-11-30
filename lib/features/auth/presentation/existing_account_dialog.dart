import 'package:flutter/material.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/widgets/rf_button.dart';

// AC8: null = cancelled (stay a guest), true = keep, false = discard.
// BOD-02 AC11: discarding also deletes progress photos, so it says so.
Future<bool?> showExistingAccountDialog(
  BuildContext context, {
  bool photos = false,
}) => showDialog<bool>(
  context: context,
  builder: (context) => ExistingAccountDialog(photos: photos),
);

class ExistingAccountDialog extends StatelessWidget {
  const ExistingAccountDialog({this.photos = false, super.key});

  final bool photos;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.existingTitle),
      content: SingleChildScrollView(
        child: Text(
          photos
              ? '${l10n.existingBody} ${l10n.existingPhotos}'
              : l10n.existingBody,
        ),
      ),
      actionsOverflowDirection: VerticalDirection.down,
      actions: [
        SizedBox(
          width: double.infinity,
          child: RfButton(
            label: l10n.existingKeep,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ),
        const SizedBox(height: RfSpace.s8),
        SizedBox(
          width: double.infinity,
          child: RfButton(
            label: l10n.existingDiscard,
            variant: RfButtonVariant.secondary,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ),
        const SizedBox(height: RfSpace.s8),
        SizedBox(
          width: double.infinity,
          child: RfButton(
            label: l10n.cancel,
            variant: RfButtonVariant.ghost,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  }
}
