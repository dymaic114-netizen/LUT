// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'preset_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$presetListHash() => r'2f0f96d373960a29966eb1dbde847a9d47dbbc36';

/// See also [PresetList].
@ProviderFor(PresetList)
final presetListProvider =
    AutoDisposeAsyncNotifierProvider<PresetList, List<PresetCard>>.internal(
  PresetList.new,
  name: r'presetListProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$presetListHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$PresetList = AutoDisposeAsyncNotifier<List<PresetCard>>;
String _$presetDetailHash() => r'5db4bbb8484e562763ceb03c5732fb19e286f41d';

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

abstract class _$PresetDetail
    extends BuildlessAutoDisposeAsyncNotifier<PresetCard?> {
  late final String uuid;

  FutureOr<PresetCard?> build(
    String uuid,
  );
}

/// See also [PresetDetail].
@ProviderFor(PresetDetail)
const presetDetailProvider = PresetDetailFamily();

/// See also [PresetDetail].
class PresetDetailFamily extends Family<AsyncValue<PresetCard?>> {
  /// See also [PresetDetail].
  const PresetDetailFamily();

  /// See also [PresetDetail].
  PresetDetailProvider call(
    String uuid,
  ) {
    return PresetDetailProvider(
      uuid,
    );
  }

  @override
  PresetDetailProvider getProviderOverride(
    covariant PresetDetailProvider provider,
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
  String? get name => r'presetDetailProvider';
}

/// See also [PresetDetail].
class PresetDetailProvider
    extends AutoDisposeAsyncNotifierProviderImpl<PresetDetail, PresetCard?> {
  /// See also [PresetDetail].
  PresetDetailProvider(
    String uuid,
  ) : this._internal(
          () => PresetDetail()..uuid = uuid,
          from: presetDetailProvider,
          name: r'presetDetailProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$presetDetailHash,
          dependencies: PresetDetailFamily._dependencies,
          allTransitiveDependencies:
              PresetDetailFamily._allTransitiveDependencies,
          uuid: uuid,
        );

  PresetDetailProvider._internal(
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
  FutureOr<PresetCard?> runNotifierBuild(
    covariant PresetDetail notifier,
  ) {
    return notifier.build(
      uuid,
    );
  }

  @override
  Override overrideWith(PresetDetail Function() create) {
    return ProviderOverride(
      origin: this,
      override: PresetDetailProvider._internal(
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
  AutoDisposeAsyncNotifierProviderElement<PresetDetail, PresetCard?>
      createElement() {
    return _PresetDetailProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is PresetDetailProvider && other.uuid == uuid;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, uuid.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin PresetDetailRef on AutoDisposeAsyncNotifierProviderRef<PresetCard?> {
  /// The parameter `uuid` of this provider.
  String get uuid;
}

class _PresetDetailProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<PresetDetail, PresetCard?>
    with PresetDetailRef {
  _PresetDetailProviderElement(super.provider);

  @override
  String get uuid => (origin as PresetDetailProvider).uuid;
}

String _$presetBatchDeleteHash() => r'af2bf9c8b9bc6fd6b8165c3f747748808428fc8d';

/// See also [PresetBatchDelete].
@ProviderFor(PresetBatchDelete)
final presetBatchDeleteProvider =
    AutoDisposeAsyncNotifierProvider<PresetBatchDelete, void>.internal(
  PresetBatchDelete.new,
  name: r'presetBatchDeleteProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$presetBatchDeleteHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$PresetBatchDelete = AutoDisposeAsyncNotifier<void>;
String _$presetTagsHash() => r'0d3c5908fedaedf60af45e3abf5f055858977381';

/// See also [PresetTags].
@ProviderFor(PresetTags)
final presetTagsProvider =
    AutoDisposeAsyncNotifierProvider<PresetTags, List<String>>.internal(
  PresetTags.new,
  name: r'presetTagsProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$presetTagsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$PresetTags = AutoDisposeAsyncNotifier<List<String>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
