// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(notificationPrefsRepository)
final notificationPrefsRepositoryProvider =
    NotificationPrefsRepositoryProvider._();

final class NotificationPrefsRepositoryProvider
    extends
        $FunctionalProvider<
          NotificationPrefsRepository,
          NotificationPrefsRepository,
          NotificationPrefsRepository
        >
    with $Provider<NotificationPrefsRepository> {
  NotificationPrefsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationPrefsRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationPrefsRepositoryHash();

  @$internal
  @override
  $ProviderElement<NotificationPrefsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NotificationPrefsRepository create(Ref ref) {
    return notificationPrefsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationPrefsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationPrefsRepository>(value),
    );
  }
}

String _$notificationPrefsRepositoryHash() =>
    r'bb780ae6031b8d214244bba9fad47d20316a688c';

@ProviderFor(notificationPrefs)
final notificationPrefsProvider = NotificationPrefsProvider._();

final class NotificationPrefsProvider
    extends
        $FunctionalProvider<
          AsyncValue<NotificationPrefs>,
          NotificationPrefs,
          Stream<NotificationPrefs>
        >
    with
        $FutureModifier<NotificationPrefs>,
        $StreamProvider<NotificationPrefs> {
  NotificationPrefsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationPrefsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationPrefsHash();

  @$internal
  @override
  $StreamProviderElement<NotificationPrefs> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<NotificationPrefs> create(Ref ref) {
    return notificationPrefs(ref);
  }
}

String _$notificationPrefsHash() => r'972379c65a81fea652be478ae7b711d45d61b956';

@ProviderFor(notificationLog)
final notificationLogProvider = NotificationLogProvider._();

final class NotificationLogProvider
    extends
        $FunctionalProvider<NotificationLog, NotificationLog, NotificationLog>
    with $Provider<NotificationLog> {
  NotificationLogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationLogProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationLogHash();

  @$internal
  @override
  $ProviderElement<NotificationLog> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NotificationLog create(Ref ref) {
    return notificationLog(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationLog value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationLog>(value),
    );
  }
}

String _$notificationLogHash() => r'00510bb3b7e0e0772ff412fb85edcc56520a9114';

@ProviderFor(centreEntries)
final centreEntriesProvider = CentreEntriesProvider._();

final class CentreEntriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CentreEntry>>,
          List<CentreEntry>,
          Stream<List<CentreEntry>>
        >
    with
        $FutureModifier<List<CentreEntry>>,
        $StreamProvider<List<CentreEntry>> {
  CentreEntriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'centreEntriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$centreEntriesHash();

  @$internal
  @override
  $StreamProviderElement<List<CentreEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<CentreEntry>> create(Ref ref) {
    return centreEntries(ref);
  }
}

String _$centreEntriesHash() => r'675d928b62a8dd1f7bdfc1279954253b336d8539';

@ProviderFor(unreadCount)
final unreadCountProvider = UnreadCountProvider._();

final class UnreadCountProvider
    extends $FunctionalProvider<AsyncValue<int>, int, Stream<int>>
    with $FutureModifier<int>, $StreamProvider<int> {
  UnreadCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadCountHash();

  @$internal
  @override
  $StreamProviderElement<int> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<int> create(Ref ref) {
    return unreadCount(ref);
  }
}

String _$unreadCountHash() => r'28c2bd7c664bbe47c7e69ee186f1b68c5240fd72';

@ProviderFor(weekSummary)
final weekSummaryProvider = WeekSummaryFamily._();

final class WeekSummaryProvider
    extends
        $FunctionalProvider<
          AsyncValue<WeekReport>,
          WeekReport,
          FutureOr<WeekReport>
        >
    with $FutureModifier<WeekReport>, $FutureProvider<WeekReport> {
  WeekSummaryProvider._({
    required WeekSummaryFamily super.from,
    required DateTime super.argument,
  }) : super(
         retry: null,
         name: r'weekSummaryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$weekSummaryHash();

  @override
  String toString() {
    return r'weekSummaryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<WeekReport> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<WeekReport> create(Ref ref) {
    final argument = this.argument as DateTime;
    return weekSummary(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is WeekSummaryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$weekSummaryHash() => r'84d79fa801c22dda7ba50c56f9ece9649d47e323';

final class WeekSummaryFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<WeekReport>, DateTime> {
  WeekSummaryFamily._()
    : super(
        retry: null,
        name: r'weekSummaryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  WeekSummaryProvider call(DateTime weekOf) =>
      WeekSummaryProvider._(argument: weekOf, from: this);

  @override
  String toString() => r'weekSummaryProvider';
}

@ProviderFor(notifier)
final notifierProvider = NotifierProvider._();

final class NotifierProvider
    extends $FunctionalProvider<Notifier, Notifier, Notifier>
    with $Provider<Notifier> {
  NotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notifierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notifierHash();

  @$internal
  @override
  $ProviderElement<Notifier> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Notifier create(Ref ref) {
    return notifier(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Notifier value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Notifier>(value),
    );
  }
}

String _$notifierHash() => r'bf13d6a11f002ae5fa635abd78fb3acd5f7a5355';

@ProviderFor(notificationScheduler)
final notificationSchedulerProvider = NotificationSchedulerProvider._();

final class NotificationSchedulerProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  NotificationSchedulerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationSchedulerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationSchedulerHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return notificationScheduler(ref);
  }
}

String _$notificationSchedulerHash() =>
    r'8302a3830011903d98fdec24592ff9d11926b0a1';
