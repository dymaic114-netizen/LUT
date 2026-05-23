// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lut_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$lutRepositoryHash() => r'ae5cb9adecf384295dfed402316e55396d10cac4';

/// See also [lutRepository].
@ProviderFor(lutRepository)
final lutRepositoryProvider = Provider<LutRepository>.internal(
  lutRepository,
  name: r'lutRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$lutRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef LutRepositoryRef = ProviderRef<LutRepository>;
String _$lutListHash() => r'5f90d3764969916140117d9f390e466e854e6e17';

/// See also [LutList].
@ProviderFor(LutList)
final lutListProvider =
    AutoDisposeAsyncNotifierProvider<LutList, List<LutItem>>.internal(
  LutList.new,
  name: r'lutListProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$lutListHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$LutList = AutoDisposeAsyncNotifier<List<LutItem>>;
String _$lutDetailHash() => r'eff1a54baf67b6b93730f56f4c577b402e20be1d';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

abstract class _$LutDetail extends BuildlessAutoDisposeAsyncNotifier<LutItem?> {
  late final String uuid;

  FutureOr<LutItem?> build(
    String uuid,
  );
}

/// See also [LutDetail].
@ProviderFor(LutDetail)
const lutDetailProvider = LutDetailFamily();

/// See also [LutDetail].
class LutDetailFamily extends Family<AsyncValue<LutItem?>> {
  /// See also [LutDetail].
  const LutDetailFamily();

  /// See also [LutDetail].
  LutDetailProvider call(
    String uuid,
  ) {
    return LutDetailProvider(
      uuid,
    );
  }

  @override
  LutDetailProvider getProviderOverride(
    covariant LutDetailProvider provider,
  ) {
    return call(
      provider.uuid,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'lutDetailProvider';
}

/// See also [LutDetail].
class LutDetailProvider
    extends AutoDisposeAsyncNotifierProviderImpl<LutDetail, LutItem?> {
  /// See also [LutDetail].
  LutDetailProvider(
    String uuid,
  ) : this._internal(
          () => LutDetail()..uuid = uuid,
          from: lutDetailProvider,
          name: r'lutDetailProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$lutDetailHash,
          dependencies: LutDetailFamily._dependencies,
          allTransitiveDependencies: LutDetailFamily._allTransitiveDependencies,
          uuid: uuid,
        );

  LutDetailProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.uuid,
  }) : super.internal();

  final String uuid;

  @override
  FutureOr<LutItem?> runNotifierBuild(
    covariant LutDetail notifier,
  ) {
    return notifier.build(
      uuid,
    );
  }

  @override
  Override overrideWith(LutDetail Function() create) {
    return ProviderOverride(
      origin: this,
      override: LutDetailProvider._internal(
        () => create()..uuid = uuid,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        uuid: uuid,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<LutDetail, LutItem?> createElement() {
    return _LutDetailProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is LutDetailProvider && other.uuid == uuid;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, uuid.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin LutDetailRef on AutoDisposeAsyncNotifierProviderRef<LutItem?> {
  /// The parameter `uuid` of this provider.
  String get uuid;
}

class _LutDetailProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<LutDetail, LutItem?>
    with LutDetailRef {
  _LutDetailProviderElement(super.provider);

  @override
  String get uuid => (origin as LutDetailProvider).uuid;
}

String _$lutImportHash() => r'600842b3f299f8b0a54dad83e3caeea86f82eb4f';

/// See also [LutImport].
@ProviderFor(LutImport)
final lutImportProvider =
    AutoDisposeAsyncNotifierProvider<LutImport, void>.internal(
  LutImport.new,
  name: r'lutImportProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$lutImportHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$LutImport = AutoDisposeAsyncNotifier<void>;
String _$lutExportHash() => r'60aa939836d5d423a2abb089c76a8d4835cb25f4';

/// See also [LutExport].
@ProviderFor(LutExport)
final lutExportProvider =
    AutoDisposeAsyncNotifierProvider<LutExport, void>.internal(
  LutExport.new,
  name: r'lutExportProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$lutExportHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$LutExport = AutoDisposeAsyncNotifier<void>;
String _$lutCategoriesHash() => r'5f24a03d095dd74ec589a646c716ea29414c5b2f';

/// See also [LutCategories].
@ProviderFor(LutCategories)
final lutCategoriesProvider =
    AutoDisposeAsyncNotifierProvider<LutCategories, List<String>>.internal(
  LutCategories.new,
  name: r'lutCategoriesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$lutCategoriesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$LutCategories = AutoDisposeAsyncNotifier<List<String>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
