// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(bodyRepository)
final bodyRepositoryProvider = BodyRepositoryProvider._();

final class BodyRepositoryProvider
    extends $FunctionalProvider<BodyRepository, BodyRepository, BodyRepository>
    with $Provider<BodyRepository> {
  BodyRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bodyRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bodyRepositoryHash();

  @$internal
  @override
  $ProviderElement<BodyRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BodyRepository create(Ref ref) {
    return bodyRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BodyRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BodyRepository>(value),
    );
  }
}

String _$bodyRepositoryHash() => r'3bb3cd221aa5b9bb4b06812f8b0c691de34cbf25';

@ProviderFor(bodyProfile)
final bodyProfileProvider = BodyProfileProvider._();

final class BodyProfileProvider
    extends
        $FunctionalProvider<
          AsyncValue<BodyProfile>,
          BodyProfile,
          Stream<BodyProfile>
        >
    with $FutureModifier<BodyProfile>, $StreamProvider<BodyProfile> {
  BodyProfileProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bodyProfileProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bodyProfileHash();

  @$internal
  @override
  $StreamProviderElement<BodyProfile> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<BodyProfile> create(Ref ref) {
    return bodyProfile(ref);
  }
}

String _$bodyProfileHash() => r'c2c9ef6400d4d8f0a9f324b5da5d265ee2e01316';

@ProviderFor(bodySnapshots)
final bodySnapshotsProvider = BodySnapshotsProvider._();

final class BodySnapshotsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<BodySnapshot>>,
          List<BodySnapshot>,
          Stream<List<BodySnapshot>>
        >
    with
        $FutureModifier<List<BodySnapshot>>,
        $StreamProvider<List<BodySnapshot>> {
  BodySnapshotsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bodySnapshotsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bodySnapshotsHash();

  @$internal
  @override
  $StreamProviderElement<List<BodySnapshot>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<BodySnapshot>> create(Ref ref) {
    return bodySnapshots(ref);
  }
}

String _$bodySnapshotsHash() => r'af700463b2783ff49995f4a664a790837f8d94af';

@ProviderFor(bodySnapshot)
final bodySnapshotProvider = BodySnapshotFamily._();

final class BodySnapshotProvider
    extends
        $FunctionalProvider<
          AsyncValue<BodySnapshot?>,
          BodySnapshot?,
          FutureOr<BodySnapshot?>
        >
    with $FutureModifier<BodySnapshot?>, $FutureProvider<BodySnapshot?> {
  BodySnapshotProvider._({
    required BodySnapshotFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'bodySnapshotProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$bodySnapshotHash();

  @override
  String toString() {
    return r'bodySnapshotProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<BodySnapshot?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<BodySnapshot?> create(Ref ref) {
    final argument = this.argument as String;
    return bodySnapshot(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is BodySnapshotProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$bodySnapshotHash() => r'dcde3f5a851b0ad672d9375eb45ac172af9f4fb5';

final class BodySnapshotFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<BodySnapshot?>, String> {
  BodySnapshotFamily._()
    : super(
        retry: null,
        name: r'bodySnapshotProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  BodySnapshotProvider call(String id) =>
      BodySnapshotProvider._(argument: id, from: this);

  @override
  String toString() => r'bodySnapshotProvider';
}

@ProviderFor(photoFiles)
final photoFilesProvider = PhotoFilesProvider._();

final class PhotoFilesProvider
    extends
        $FunctionalProvider<
          AsyncValue<PhotoFiles>,
          PhotoFiles,
          FutureOr<PhotoFiles>
        >
    with $FutureModifier<PhotoFiles>, $FutureProvider<PhotoFiles> {
  PhotoFilesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'photoFilesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$photoFilesHash();

  @$internal
  @override
  $FutureProviderElement<PhotoFiles> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<PhotoFiles> create(Ref ref) {
    return photoFiles(ref);
  }
}

String _$photoFilesHash() => r'a3dc27b62026358363c4c2767cc86ca4e9717c7b';

@ProviderFor(photoRepository)
final photoRepositoryProvider = PhotoRepositoryProvider._();

final class PhotoRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<PhotoRepository>,
          PhotoRepository,
          FutureOr<PhotoRepository>
        >
    with $FutureModifier<PhotoRepository>, $FutureProvider<PhotoRepository> {
  PhotoRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'photoRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$photoRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<PhotoRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PhotoRepository> create(Ref ref) {
    return photoRepository(ref);
  }
}

String _$photoRepositoryHash() => r'a3277d4571b85cf20676993a430fb9bd28536e3f';

@ProviderFor(progressPhotos)
final progressPhotosProvider = ProgressPhotosProvider._();

final class ProgressPhotosProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ProgressPhoto>>,
          List<ProgressPhoto>,
          Stream<List<ProgressPhoto>>
        >
    with
        $FutureModifier<List<ProgressPhoto>>,
        $StreamProvider<List<ProgressPhoto>> {
  ProgressPhotosProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'progressPhotosProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$progressPhotosHash();

  @$internal
  @override
  $StreamProviderElement<List<ProgressPhoto>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ProgressPhoto>> create(Ref ref) {
    return progressPhotos(ref);
  }
}

String _$progressPhotosHash() => r'a01d4ff738ba632eb7347b548a7dbf2d22df2e07';

@ProviderFor(photoGhostOn)
final photoGhostOnProvider = PhotoGhostOnProvider._();

final class PhotoGhostOnProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  PhotoGhostOnProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'photoGhostOnProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$photoGhostOnHash();

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return photoGhostOn(ref);
  }
}

String _$photoGhostOnHash() => r'8ff4f9c53ebe29e4bc751fc9dcdec53db7aa2eca';

@ProviderFor(photoCameraFactory)
final photoCameraFactoryProvider = PhotoCameraFactoryProvider._();

final class PhotoCameraFactoryProvider
    extends
        $FunctionalProvider<
          PhotoCamera Function(),
          PhotoCamera Function(),
          PhotoCamera Function()
        >
    with $Provider<PhotoCamera Function()> {
  PhotoCameraFactoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'photoCameraFactoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$photoCameraFactoryHash();

  @$internal
  @override
  $ProviderElement<PhotoCamera Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PhotoCamera Function() create(Ref ref) {
    return photoCameraFactory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PhotoCamera Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PhotoCamera Function()>(value),
    );
  }
}

String _$photoCameraFactoryHash() =>
    r'586938fbd401faf8942ef8d0a4daa1c7c29f019d';

@ProviderFor(hasProgressPhotos)
final hasProgressPhotosProvider = HasProgressPhotosProvider._();

final class HasProgressPhotosProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  HasProgressPhotosProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hasProgressPhotosProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hasProgressPhotosHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return hasProgressPhotos(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$hasProgressPhotosHash() => r'423885aa7364c3746ff3901a99505cfc82269596';
