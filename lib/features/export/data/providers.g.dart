// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(dataExporter)
final dataExporterProvider = DataExporterProvider._();

final class DataExporterProvider
    extends $FunctionalProvider<DataExporter, DataExporter, DataExporter>
    with $Provider<DataExporter> {
  DataExporterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dataExporterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dataExporterHash();

  @$internal
  @override
  $ProviderElement<DataExporter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DataExporter create(Ref ref) {
    return dataExporter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DataExporter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DataExporter>(value),
    );
  }
}

String _$dataExporterHash() => r'94277a8e7252e860e74e6ab53149efc1eff48e3e';

@ProviderFor(exportShare)
final exportShareProvider = ExportShareProvider._();

final class ExportShareProvider
    extends $FunctionalProvider<ExportShare, ExportShare, ExportShare>
    with $Provider<ExportShare> {
  ExportShareProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exportShareProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$exportShareHash();

  @$internal
  @override
  $ProviderElement<ExportShare> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ExportShare create(Ref ref) {
    return exportShare(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExportShare value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExportShare>(value),
    );
  }
}

String _$exportShareHash() => r'8fd31385a50fd094e0f41591cb72b9de515f3482';
