import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/auth/data/providers.dart';
import '../features/auth/presentation/account_screen.dart';
import '../features/auth/presentation/delete_account_screen.dart';
import '../features/auth/presentation/email_sign_in_screen.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/body/presentation/body_details_screen.dart';
import '../features/body/presentation/body_form_screen.dart';
import '../features/body/presentation/body_history_screen.dart';
import '../features/body/presentation/photo_capture_screen.dart';
import '../features/body/presentation/photo_view_screen.dart';
import '../features/body/presentation/photos_screen.dart';
import '../features/export/presentation/export_screen.dart';
import '../features/goals/presentation/goal_check_ins_screen.dart';
import '../features/goals/presentation/goal_form_screen.dart';
import '../features/goals/presentation/goals_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/library/presentation/custom_exercise_form.dart';
import '../features/library/presentation/exercise_detail_screen.dart';
import '../features/library/presentation/library_screen.dart';
import '../features/logger/presentation/logger_screen.dart';
import '../features/logger/presentation/summary_screen.dart';
import '../features/notifications/domain/notification_planner.dart';
import '../features/notifications/presentation/centre_screen.dart';
import '../features/notifications/presentation/notifications_settings_screen.dart';
import '../features/notifications/presentation/week_report_screen.dart';
import '../features/onboarding/data/providers.dart';
import '../features/onboarding/presentation/about_you_screen.dart';
import '../features/onboarding/presentation/goal_level_screen.dart';
import '../features/onboarding/presentation/plan_screen.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import '../features/progress/domain/progress_rules.dart';
import '../features/progress/presentation/progress_screen.dart';
import '../features/schedule/presentation/cycle_editor_screen.dart';
import '../features/schedule/presentation/cycles_screen.dart';
import '../features/schedule/presentation/schedule_screen.dart';
import '../features/settings/presentation/backup_screen.dart';
import '../features/settings/presentation/plates_screen.dart';
import '../features/settings/presentation/profile_screen.dart';
import '../features/workout/presentation/template_editor_screen.dart';
import '../features/workout/presentation/workouts_screen.dart';
import 'shell.dart';
import 'widgets/rf_page.dart';

part 'router.g.dart';

abstract final class Routes {
  static const start = '/';
  static const welcome = '/welcome';
  static const onboarding = '/onboarding';
  static const onboardingAbout = '/onboarding/about';
  static const signIn = '/sign-in';
  static const signInEmail = '/sign-in/email';
  static const account = '/account';
  static const home = '/home';
  // LOG-01 screen 02, full screen over the tabs.
  static const workout = '/workout';
  // LOG-05 screen 16, full screen over the tabs.
  static String summary(String id, {bool afterFinish = false}) => Uri(
    path: '/summary/$id',
    queryParameters: afterFinish ? {'after': 'finish'} : null,
  ).toString();
  static const schedule = '/schedule';
  static const library = '/library';
  static String exercise(String id) =>
      '/library/exercise/${Uri.encodeComponent(id)}';
  static const exerciseNew = '/library/new';
  static String exerciseEdit(String id) => '${exercise(id)}/edit';
  static const progress = '/progress';
  static const body = '/progress/body';
  static const bodyNew = '/progress/body/new';
  static String bodySnapshot(String id) => '/progress/body/$id';
  static const goals = '/progress/goals';
  static const goalNew = '/progress/goals/new';
  // GOL-02 AC5: [focus] is 'deadline' or 'target'.
  static String goalEdit(String id, {String? focus}) =>
      '/progress/goals/$id/edit${focus == null ? '' : '?focus=$focus'}';
  static String goalCheckIns(String id) => '/progress/goals/$id/check-ins';
  static const photos = '/progress/photos';
  static String photo(String id) => '/progress/photos/$id';
  // Full screen, outside the tab shell.
  static const photoAdd = '/photos/add';
  static const profile = '/profile';
  static const plates = '/profile/plates';
  static const bodyDetails = '/profile/about';
  static const notificationSettings = '/profile/notifications';
  static const notifications = '/notifications';
  static const centreSettings = '/notifications/settings';
  // NTF-01 AC3: the week holding [day], as its Monday.
  static String report(DateTime day) => reportTarget(weekStart(day));

  static const backup = '/profile/backup';
  static const export = '/profile/export';
  static const deleteAccount = '/delete-account';
  static const deleteExport = '/delete-account/export';
  static const workouts = '/schedule/workouts';
  static const workoutNew = '/schedule/workouts/new';
  static String workoutEdit(String id) => '/schedule/workouts/$id';
  static String workoutCopy(String id) =>
      Uri(path: workoutNew, queryParameters: {'copyOf': id}).toString();
  static const onboardingPlan = '/onboarding/plan';
  static const cycles = '/schedule/cycles';
  static const cycleNew = '/schedule/cycles/new';
  static String cycleEdit(String id, {int? day}) =>
      '/schedule/cycles/$id${day == null ? '' : '?day=$day'}';
  static String cycleCopy(String id) =>
      Uri(path: cycleNew, queryParameters: {'copyOf': id}).toString();
}

// AUTH-01 AC1, ONB-01 AC1/AC2: both gates come from Drift, so they are known
// offline and without Firebase. While they load, the blank start route shows.
String? appRedirect(
  AsyncValue<bool> choiceMade,
  AsyncValue<bool> onboarded,
  String location,
) {
  bool loading(AsyncValue<bool> v) => v.isLoading && !v.hasValue;
  if (loading(choiceMade)) return null;
  final onWelcome = location == Routes.welcome;
  final onSignIn = location.startsWith(Routes.signIn);
  if (!(choiceMade.value ?? false)) {
    return onWelcome || onSignIn ? null : Routes.welcome;
  }
  if (loading(onboarded)) return null;
  final onOnboarding = location.startsWith(Routes.onboarding);
  // Account (09b) follows a sign-in, before or after onboarding.
  final onAccount = location == Routes.account;
  if (!(onboarded.value ?? false)) {
    // Sign in stays put while a just-finished sign-in moves on to Account.
    return onOnboarding || onAccount || onSignIn ? null : Routes.onboarding;
  }
  return location == Routes.start || onWelcome || onOnboarding
      ? Routes.home
      : null;
}

// UI-05 AC2: every screen, unless [fullWidth], is an RfPage.
GoRoute _page({
  required String path,
  required GoRouterWidgetBuilder builder,
  List<RouteBase> routes = const [],
  bool twoColumns = false,
  bool fullWidth = false,
}) => GoRoute(
  path: path,
  routes: routes,
  builder: (context, state) => fullWidth
      ? builder(context, state)
      : RfPage(twoColumns: twoColumns, child: builder(context, state)),
);

/// App router. `indexedStack` keeps every tab's state alive (FND-01 AC6).
@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final gate = ValueNotifier(0);
  ref
    ..listen(authChoiceMadeProvider, (_, _) => gate.value++)
    ..listen(onboardingDoneProvider, (_, _) => gate.value++);
  final router = GoRouter(
    initialLocation: Routes.start,
    refreshListenable: gate,
    redirect: (context, state) => appRedirect(
      ref.read(authChoiceMadeProvider),
      ref.read(onboardingDoneProvider),
      state.matchedLocation,
    ),
    routes: [
      _page(path: Routes.start, builder: (context, state) => const Scaffold()),
      _page(
        path: Routes.workout,
        builder: (context, state) => const LoggerScreen(),
      ),
      _page(
        path: Routes.photoAdd,
        fullWidth: true,
        builder: (context, state) => const PhotoCaptureScreen(),
      ),
      _page(
        path: '/summary/:id',
        builder: (context, state) => SummaryScreen(
          sessionId: state.pathParameters['id']!,
          afterFinish: state.uri.queryParameters['after'] == 'finish',
        ),
      ),
      _page(
        path: Routes.notifications,
        builder: (context, state) => const CentreScreen(),
        routes: [
          _page(
            path: 'settings',
            builder: (context, state) => const NotificationsSettingsScreen(),
          ),
        ],
      ),
      _page(
        path: '/report/:week',
        builder: (context, state) => WeekReportScreen(
          week: switch (DateTime.tryParse(state.pathParameters['week']!)) {
            final d? => DateTime.utc(d.year, d.month, d.day),
            null => DateTime.now().toUtc(),
          },
        ),
      ),
      _page(
        path: Routes.account,
        builder: (context, state) => const AccountScreen(),
      ),
      // Outside the tabs, so it can't be left while it deletes (DEL-01).
      _page(
        path: Routes.deleteAccount,
        builder: (context, state) => const DeleteAccountScreen(),
        routes: [
          // Pushing the tab's own route from here would show the tabs twice.
          _page(
            path: 'export',
            builder: (context, state) => const ExportScreen(),
          ),
        ],
      ),
      _page(
        path: Routes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      _page(
        path: Routes.onboarding,
        builder: (context, state) => const GoalLevelScreen(),
        routes: [
          _page(
            path: 'about',
            builder: (context, state) => const AboutYouScreen(),
          ),
          _page(path: 'plan', builder: (context, state) => const PlanScreen()),
        ],
      ),
      _page(
        path: Routes.signIn,
        builder: (context, state) => const SignInScreen(),
        routes: [
          _page(
            path: 'email',
            builder: (context, state) => const EmailSignInScreen(),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              _page(
                path: Routes.home,
                twoColumns: true,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              _page(
                path: Routes.schedule,
                builder: (context, state) => const ScheduleScreen(),
                routes: [
                  _page(
                    path: 'cycles',
                    builder: (context, state) => const CyclesScreen(),
                    routes: [
                      _page(
                        path: 'new',
                        builder: (context, state) => CycleEditorScreen(
                          copyOf: state.uri.queryParameters['copyOf'],
                        ),
                      ),
                      _page(
                        path: ':id',
                        builder: (context, state) => CycleEditorScreen(
                          id: state.pathParameters['id'],
                          openDay: int.tryParse(
                            state.uri.queryParameters['day'] ?? '',
                          ),
                        ),
                      ),
                    ],
                  ),
                  _page(
                    path: 'workouts',
                    builder: (context, state) => const WorkoutsScreen(),
                    routes: [
                      // Before ':id', so "new" is not read as an id.
                      _page(
                        path: 'new',
                        builder: (context, state) => TemplateEditorScreen(
                          copyOf: state.uri.queryParameters['copyOf'],
                        ),
                      ),
                      _page(
                        path: ':id',
                        builder: (context, state) => TemplateEditorScreen(
                          id: state.pathParameters['id'],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              _page(
                path: Routes.library,
                builder: (context, state) => const LibraryScreen(),
                routes: [
                  _page(
                    path: 'new',
                    builder: (context, state) => const CustomExerciseForm(),
                  ),
                  _page(
                    path: 'exercise/:id',
                    builder: (context, state) =>
                        ExerciseDetailScreen(id: state.pathParameters['id']!),
                    routes: [
                      _page(
                        path: 'edit',
                        builder: (context, state) =>
                            CustomExerciseForm(id: state.pathParameters['id']),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              _page(
                path: Routes.progress,
                twoColumns: true,
                builder: (context, state) => const ProgressScreen(),
                routes: [
                  _page(
                    path: 'body',
                    builder: (context, state) => const BodyHistoryScreen(),
                    routes: [
                      _page(
                        path: 'new',
                        builder: (context, state) => const BodyFormScreen(),
                      ),
                      _page(
                        path: ':id',
                        builder: (context, state) =>
                            BodySnapshotScreen(id: state.pathParameters['id']!),
                      ),
                    ],
                  ),
                  _page(
                    path: 'photos',
                    builder: (context, state) => const PhotosScreen(),
                    routes: [
                      _page(
                        path: ':id',
                        fullWidth: true,
                        builder: (context, state) =>
                            PhotoViewScreen(id: state.pathParameters['id']!),
                      ),
                    ],
                  ),
                  _page(
                    path: 'goals',
                    builder: (context, state) => const GoalsScreen(),
                    routes: [
                      _page(
                        path: 'new',
                        builder: (context, state) => const GoalFormScreen(),
                      ),
                      _page(
                        path: ':id/edit',
                        builder: (context, state) => GoalFormScreen(
                          id: state.pathParameters['id'],
                          focus: GoalFormFocus.values
                              .asNameMap()[state.uri.queryParameters['focus']],
                        ),
                      ),
                      _page(
                        path: ':id/check-ins',
                        builder: (context, state) =>
                            GoalCheckInsScreen(id: state.pathParameters['id']!),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              _page(
                path: Routes.profile,
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  _page(
                    path: 'plates',
                    builder: (context, state) => const PlatesScreen(),
                  ),
                  _page(
                    path: 'about',
                    builder: (context, state) => const BodyDetailsScreen(),
                  ),
                  _page(
                    path: 'notifications',
                    builder: (context, state) =>
                        const NotificationsSettingsScreen(),
                  ),
                  _page(
                    path: 'backup',
                    builder: (context, state) => const BackupScreen(),
                  ),
                  _page(
                    path: 'export',
                    builder: (context, state) => const ExportScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    gate.dispose();
  });
  return router;
}
