// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'image_caches.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(catalogImage)
final catalogImageProvider = CatalogImageProvider._();

final class CatalogImageProvider
    extends $FunctionalProvider<ImageLoader, ImageLoader, ImageLoader>
    with $Provider<ImageLoader> {
  CatalogImageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'catalogImageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$catalogImageHash();

  @$internal
  @override
  $ProviderElement<ImageLoader> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ImageLoader create(Ref ref) {
    return catalogImage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ImageLoader value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ImageLoader>(value),
    );
  }
}

String _$catalogImageHash() => r'be8e0102ce024aff5fa025d7d7faca075d127797';

@ProviderFor(accountImage)
final accountImageProvider = AccountImageProvider._();

final class AccountImageProvider
    extends $FunctionalProvider<ImageLoader, ImageLoader, ImageLoader>
    with $Provider<ImageLoader> {
  AccountImageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountImageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountImageHash();

  @$internal
  @override
  $ProviderElement<ImageLoader> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ImageLoader create(Ref ref) {
    return accountImage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ImageLoader value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ImageLoader>(value),
    );
  }
}

String _$accountImageHash() => r'1dd845194ca8b2a76d4a9afebf022728b5971d15';
