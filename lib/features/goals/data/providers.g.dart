// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(goalRepository)
final goalRepositoryProvider = GoalRepositoryProvider._();

final class GoalRepositoryProvider
    extends $FunctionalProvider<GoalRepository, GoalRepository, GoalRepository>
    with $Provider<GoalRepository> {
  GoalRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'goalRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$goalRepositoryHash();

  @$internal
  @override
  $ProviderElement<GoalRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoalRepository create(Ref ref) {
    return goalRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoalRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoalRepository>(value),
    );
  }
}

String _$goalRepositoryHash() => r'ffd358a8b521ae581fcaf58a8c55667d871c8259';

@ProviderFor(goals)
final goalsProvider = GoalsProvider._();

final class GoalsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Goal>>,
          List<Goal>,
          Stream<List<Goal>>
        >
    with $FutureModifier<List<Goal>>, $StreamProvider<List<Goal>> {
  GoalsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'goalsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$goalsHash();

  @$internal
  @override
  $StreamProviderElement<List<Goal>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Goal>> create(Ref ref) {
    return goals(ref);
  }
}

String _$goalsHash() => r'71f302ceb94bb61812897048d168cff290b1f31b';

@ProviderFor(goalHistory)
final goalHistoryProvider = GoalHistoryFamily._();

final class GoalHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Measurement>>,
          List<Measurement>,
          FutureOr<List<Measurement>>
        >
    with
        $FutureModifier<List<Measurement>>,
        $FutureProvider<List<Measurement>> {
  GoalHistoryProvider._({
    required GoalHistoryFamily super.from,
    required (GoalType, String?, {DateTime? since}) super.argument,
  }) : super(
         retry: null,
         name: r'goalHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$goalHistoryHash();

  @override
  String toString() {
    return r'goalHistoryProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<Measurement>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Measurement>> create(Ref ref) {
    final argument = this.argument as (GoalType, String?, {DateTime? since});
    return goalHistory(ref, argument.$1, argument.$2, since: argument.since);
  }

  @override
  bool operator ==(Object other) {
    return other is GoalHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$goalHistoryHash() => r'f5e476fab71f13976d001263fda2057e7d4c0cce';

final class GoalHistoryFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<Measurement>>,
          (GoalType, String?, {DateTime? since})
        > {
  GoalHistoryFamily._()
    : super(
        retry: null,
        name: r'goalHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GoalHistoryProvider call(
    GoalType type,
    String? exerciseId, {
    DateTime? since,
  }) => GoalHistoryProvider._(
    argument: (type, exerciseId, since: since),
    from: this,
  );

  @override
  String toString() => r'goalHistoryProvider';
}

@ProviderFor(goalStatusOf)
final goalStatusOfProvider = GoalStatusOfFamily._();

final class GoalStatusOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<GoalStatus>,
          GoalStatus,
          FutureOr<GoalStatus>
        >
    with $FutureModifier<GoalStatus>, $FutureProvider<GoalStatus> {
  GoalStatusOfProvider._({
    required GoalStatusOfFamily super.from,
    required Goal super.argument,
  }) : super(
         retry: null,
         name: r'goalStatusOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$goalStatusOfHash();

  @override
  String toString() {
    return r'goalStatusOfProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<GoalStatus> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<GoalStatus> create(Ref ref) {
    final argument = this.argument as Goal;
    return goalStatusOf(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GoalStatusOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$goalStatusOfHash() => r'aa7c33fe7a425021fd8f325312dfdd3785976821';

final class GoalStatusOfFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<GoalStatus>, Goal> {
  GoalStatusOfFamily._()
    : super(
        retry: null,
        name: r'goalStatusOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GoalStatusOfProvider call(Goal goal) =>
      GoalStatusOfProvider._(argument: goal, from: this);

  @override
  String toString() => r'goalStatusOfProvider';
}

@ProviderFor(goalSettler)
final goalSettlerProvider = GoalSettlerProvider._();

final class GoalSettlerProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  GoalSettlerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'goalSettlerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$goalSettlerHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return goalSettler(ref);
  }
}

String _$goalSettlerHash() => r'0ca5919dfb73de6237c19ac31ddbe0fe67bb99d5';

@ProviderFor(homeGoalOf)
final homeGoalOfProvider = HomeGoalOfProvider._();

final class HomeGoalOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<Goal?>,
          AsyncValue<Goal?>,
          AsyncValue<Goal?>
        >
    with $Provider<AsyncValue<Goal?>> {
  HomeGoalOfProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeGoalOfProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeGoalOfHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<Goal?>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<Goal?> create(Ref ref) {
    return homeGoalOf(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<Goal?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<Goal?>>(value),
    );
  }
}

String _$homeGoalOfHash() => r'5b45461e22054a6bd012361567be1298e82e7512';

@ProviderFor(goalLifts)
final goalLiftsProvider = GoalLiftsProvider._();

final class GoalLiftsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<({double current, String id, String name})>>,
          List<({double current, String id, String name})>,
          FutureOr<List<({double current, String id, String name})>>
        >
    with
        $FutureModifier<List<({double current, String id, String name})>>,
        $FutureProvider<List<({double current, String id, String name})>> {
  GoalLiftsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'goalLiftsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$goalLiftsHash();

  @$internal
  @override
  $FutureProviderElement<List<({double current, String id, String name})>>
  $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<({double current, String id, String name})>> create(Ref ref) {
    return goalLifts(ref);
  }
}

String _$goalLiftsHash() => r'a22bc0daff5b2f219a4bb807686babb0424bd803';

@ProviderFor(goalLiftName)
final goalLiftNameProvider = GoalLiftNameFamily._();

final class GoalLiftNameProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  GoalLiftNameProvider._({
    required GoalLiftNameFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'goalLiftNameProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$goalLiftNameHash();

  @override
  String toString() {
    return r'goalLiftNameProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    final argument = this.argument as String;
    return goalLiftName(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GoalLiftNameProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$goalLiftNameHash() => r'3e460794ea89ed0638818b3e38811c7c6565c19a';

final class GoalLiftNameFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<String>, String> {
  GoalLiftNameFamily._()
    : super(
        retry: null,
        name: r'goalLiftNameProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GoalLiftNameProvider call(String id) =>
      GoalLiftNameProvider._(argument: id, from: this);

  @override
  String toString() => r'goalLiftNameProvider';
}

@ProviderFor(goalCheckInRepository)
final goalCheckInRepositoryProvider = GoalCheckInRepositoryProvider._();

final class GoalCheckInRepositoryProvider
    extends
        $FunctionalProvider<
          GoalCheckInRepository,
          GoalCheckInRepository,
          GoalCheckInRepository
        >
    with $Provider<GoalCheckInRepository> {
  GoalCheckInRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'goalCheckInRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$goalCheckInRepositoryHash();

  @$internal
  @override
  $ProviderElement<GoalCheckInRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GoalCheckInRepository create(Ref ref) {
    return goalCheckInRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoalCheckInRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoalCheckInRepository>(value),
    );
  }
}

String _$goalCheckInRepositoryHash() =>
    r'e3ab41d250f2ab6de2de9e20dd95a67fa5dab691';

@ProviderFor(goalCheckIns)
final goalCheckInsProvider = GoalCheckInsProvider._();

final class GoalCheckInsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, List<GoalCheckIn>>>,
          Map<String, List<GoalCheckIn>>,
          Stream<Map<String, List<GoalCheckIn>>>
        >
    with
        $FutureModifier<Map<String, List<GoalCheckIn>>>,
        $StreamProvider<Map<String, List<GoalCheckIn>>> {
  GoalCheckInsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'goalCheckInsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$goalCheckInsHash();

  @$internal
  @override
  $StreamProviderElement<Map<String, List<GoalCheckIn>>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Map<String, List<GoalCheckIn>>> create(Ref ref) {
    return goalCheckIns(ref);
  }
}

String _$goalCheckInsHash() => r'7f00281993d9d8bd76ac43a0da48c914310d2723';

@ProviderFor(goalCheckInsOf)
final goalCheckInsOfProvider = GoalCheckInsOfFamily._();

final class GoalCheckInsOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<GoalCheckIn>>,
          List<GoalCheckIn>,
          Stream<List<GoalCheckIn>>
        >
    with
        $FutureModifier<List<GoalCheckIn>>,
        $StreamProvider<List<GoalCheckIn>> {
  GoalCheckInsOfProvider._({
    required GoalCheckInsOfFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'goalCheckInsOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$goalCheckInsOfHash();

  @override
  String toString() {
    return r'goalCheckInsOfProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<GoalCheckIn>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<GoalCheckIn>> create(Ref ref) {
    final argument = this.argument as String;
    return goalCheckInsOf(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GoalCheckInsOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$goalCheckInsOfHash() => r'4ac87a5e81942916c2359a979e0351ea944c3633';

final class GoalCheckInsOfFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<GoalCheckIn>>, String> {
  GoalCheckInsOfFamily._()
    : super(
        retry: null,
        name: r'goalCheckInsOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GoalCheckInsOfProvider call(String goalId) =>
      GoalCheckInsOfProvider._(argument: goalId, from: this);

  @override
  String toString() => r'goalCheckInsOfProvider';
}

@ProviderFor(goalDriftOf)
final goalDriftOfProvider = GoalDriftOfFamily._();

final class GoalDriftOfProvider
    extends
        $FunctionalProvider<
          AsyncValue<Drift?>,
          AsyncValue<Drift?>,
          AsyncValue<Drift?>
        >
    with $Provider<AsyncValue<Drift?>> {
  GoalDriftOfProvider._({
    required GoalDriftOfFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'goalDriftOfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$goalDriftOfHash();

  @override
  String toString() {
    return r'goalDriftOfProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<Drift?>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<Drift?> create(Ref ref) {
    final argument = this.argument as String;
    return goalDriftOf(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<Drift?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<Drift?>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GoalDriftOfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$goalDriftOfHash() => r'c780b0609bd7404512ef09c2727b62bfbf712b5e';

final class GoalDriftOfFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<Drift?>, String> {
  GoalDriftOfFamily._()
    : super(
        retry: null,
        name: r'goalDriftOfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  GoalDriftOfProvider call(String goalId) =>
      GoalDriftOfProvider._(argument: goalId, from: this);

  @override
  String toString() => r'goalDriftOfProvider';
}

@ProviderFor(goalCheckInRecorder)
final goalCheckInRecorderProvider = GoalCheckInRecorderProvider._();

final class GoalCheckInRecorderProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  GoalCheckInRecorderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'goalCheckInRecorderProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$goalCheckInRecorderHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return goalCheckInRecorder(ref);
  }
}

String _$goalCheckInRecorderHash() =>
    r'fb52c9f96bfab52c1f2b5f353494460fb1bf64ba';

@ProviderFor(goalsNewlyDrifting)
final goalsNewlyDriftingProvider = GoalsNewlyDriftingProvider._();

final class GoalsNewlyDriftingProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<(Goal, GoalCheckIn)>>,
          List<(Goal, GoalCheckIn)>,
          FutureOr<List<(Goal, GoalCheckIn)>>
        >
    with
        $FutureModifier<List<(Goal, GoalCheckIn)>>,
        $FutureProvider<List<(Goal, GoalCheckIn)>> {
  GoalsNewlyDriftingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'goalsNewlyDriftingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$goalsNewlyDriftingHash();

  @$internal
  @override
  $FutureProviderElement<List<(Goal, GoalCheckIn)>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<(Goal, GoalCheckIn)>> create(Ref ref) {
    return goalsNewlyDrifting(ref);
  }
}

String _$goalsNewlyDriftingHash() =>
    r'382f0c4b4b022b69abbd6db824e4b80fdf4af802';
