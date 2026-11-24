import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/router.dart';
import '../data/providers.dart';

// NTF-01 AC7: Home's way into the centre; the count is in the label too.
class BellButton extends ConsumerWidget {
  const BellButton({super.key});

  static const bellKey = ValueKey('home.bell');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(unreadCountProvider).value ?? 0;
    final label = AppLocalizations.of(context).bellLabel(count);
    return IconButton(
      key: bellKey,
      tooltip: label,
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text(
          '$count',
          style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
        ),
        child: const Icon(Icons.notifications_outlined),
      ),
      onPressed: () => context.push(Routes.notifications),
    );
  }
}
