import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/rf_scales.dart';
import '../../../app/widgets/rf_page.dart';
import '../../auth/presentation/pending_deletion_banner.dart';
import '../../auth/presentation/restore_card.dart';
import '../../auth/presentation/verify_email_banner.dart';
import '../../goals/data/providers.dart';
import '../../goals/presentation/goal_card.dart';
import '../../schedule/data/providers.dart';
import '../../workout/data/providers.dart';
import 'cycle_strip.dart';
import 'home_header.dart';
import 'home_stats.dart';
import 'restoring_line.dart';
import 'streak_chip.dart';
import 'today_card.dart';

// Home, screen 01 (UI-01): greeting, notices, the PRG-02 streak, the cycle
// strip, today's card, stats and the goal. Scrolls so the card's actions fit at 200 % text (NFR-06).
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  var _ready = false;

  @override
  Widget build(BuildContext context) {
    // Records missed / rest days while Home is shown (SCH-02 AC6, AC7).
    ref.listen(cycleSettlerProvider, (_, _) {});
    // Marks goals achieved as data arrives (GOL-01 AC6).
    ref.listen(goalSettlerProvider, (_, _) {});
    // UI-10 AC2: the stats wait for today's card (plan and workouts), so
    // nothing jumps under it. Only the first load: a cycle change reloads
    // the plan, and Home shouldn't blank then.
    bool settled(AsyncValue<Object?> v) => v.hasValue || v.hasError;
    _ready =
        _ready ||
        settled(ref.watch(cycleTodayProvider)) &&
            settled(ref.watch(templatesProvider));
    final ready = _ready;
    // UI-10 AC1: at large text the stacked strip fills the screen; the next
    // step comes first.
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: RfSpace.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const HomeHeader(),
              const PendingDeletionBanner(),
              const VerifyEmailBanner(),
              const RestoringLine(),
              const HomeRestoreCard(),
              if (ready)
                RfColumns(
                  start: large
                      ? const [StreakChip(), TodayCard(), CycleStrip()]
                      : const [StreakChip(), CycleStrip(), TodayCard()],
                  end: const [HomeStats(), GoalCard()],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
