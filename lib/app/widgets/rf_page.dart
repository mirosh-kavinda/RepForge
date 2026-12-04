import 'package:flutter/material.dart';

import '../theme/rf_scales.dart';

// UI-05: a screen centred in a readable width on tablets. The same widgets at
// every size, so the screen keeps its state when the window changes.
class RfPage extends StatelessWidget {
  const RfPage({required this.child, this.twoColumns = false, super.key});

  final Widget child;

  // Wider where there is room for two columns.
  final bool twoColumns;

  @override
  Widget build(BuildContext context) {
    // A phone on its side is wide but low (AC5).
    final low = MediaQuery.sizeOf(context).height < RfSize.tabletMinHeight;
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: LayoutBuilder(
        builder: (context, box) => Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: low
                  ? double.infinity
                  : twoColumns && box.maxWidth >= RfSize.wideMinWidth
                  ? RfSize.twoColumnMaxWidth
                  : RfSize.pageMaxWidth,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

// [start] and [end] one above the other, or side by side with room (AC3).
class RfColumns extends StatefulWidget {
  const RfColumns({required this.start, required this.end, super.key});

  final List<Widget> start;
  final List<Widget> end;

  @override
  State<RfColumns> createState() => _RfColumnsState();
}

class _RfColumnsState extends State<RfColumns> {
  // AC4: global keys move each section between the two layouts instead of
  // rebuilding it, so its state (a busy flag, Show all) survives a resize.
  final _keys = <int, GlobalKey>{};

  Widget _keep(int slot, Widget child) =>
      KeyedSubtree(key: _keys.putIfAbsent(slot, GlobalKey.new), child: child);

  @override
  Widget build(BuildContext context) {
    final low = MediaQuery.sizeOf(context).height < RfSize.tabletMinHeight;
    final start = [for (final (i, w) in widget.start.indexed) _keep(i, w)];
    final end = [for (final (i, w) in widget.end.indexed) _keep(1000 + i, w)];
    Widget column(List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
    return LayoutBuilder(
      builder: (context, box) => low || box.maxWidth < RfSize.twoColumnMinWidth
          ? column([...start, ...end])
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: column(start)),
                const SizedBox(width: RfSpace.s16),
                Expanded(child: column(end)),
              ],
            ),
    );
  }
}
