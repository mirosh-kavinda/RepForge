// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deletion_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(accountDeletion)
final accountDeletionProvider = AccountDeletionProvider._();

final class AccountDeletionProvider
    extends
        $FunctionalProvider<AccountDeletion, AccountDeletion, AccountDeletion>
    with $Provider<AccountDeletion> {
  AccountDeletionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountDeletionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountDeletionHash();

  @$internal
  @override
  $ProviderElement<AccountDeletion> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AccountDeletion create(Ref ref) {
    return accountDeletion(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AccountDeletion value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AccountDeletion>(value),
    );
  }
}

String _$accountDeletionHash() => r'7c25bbfcab59c68149db2ba5d0a493732c3abd22';

@ProviderFor(deletionPending)
final deletionPendingProvider = DeletionPendingProvider._();

final class DeletionPendingProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  DeletionPendingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deletionPendingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deletionPendingHash();

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return deletionPending(ref);
  }
}

String _$deletionPendingHash() => r'e715bb0cb8e76ad5b2c8dfd8721e2f6b3e443932';
