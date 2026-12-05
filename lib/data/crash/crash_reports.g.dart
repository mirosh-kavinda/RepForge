// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'crash_reports.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(crashReportsPref)
final crashReportsPrefProvider = CrashReportsPrefProvider._();

final class CrashReportsPrefProvider
    extends
        $FunctionalProvider<
          CrashReportsPref,
          CrashReportsPref,
          CrashReportsPref
        >
    with $Provider<CrashReportsPref> {
  CrashReportsPrefProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'crashReportsPrefProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$crashReportsPrefHash();

  @$internal
  @override
  $ProviderElement<CrashReportsPref> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CrashReportsPref create(Ref ref) {
    return crashReportsPref(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CrashReportsPref value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CrashReportsPref>(value),
    );
  }
}

String _$crashReportsPrefHash() => r'531d3f4a3bc98d944040161247de2244d530aba9';

@ProviderFor(crashReportsOn)
final crashReportsOnProvider = CrashReportsOnProvider._();

final class CrashReportsOnProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  CrashReportsOnProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'crashReportsOnProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$crashReportsOnHash();

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return crashReportsOn(ref);
  }
}

String _$crashReportsOnHash() => r'a61b2ec6d8ad55c4e96b2fde82d46be77128fd04';
