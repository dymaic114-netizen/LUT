// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'param_search_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$presetSearchRepositoryHash() =>
    r'35bb82caffdefed1f0266f351b48a1bcb6127126';

/// See also [presetSearchRepository].
@ProviderFor(presetSearchRepository)
final presetSearchRepositoryProvider = Provider<PresetRepository>.internal(
  presetSearchRepository,
  name: r'presetSearchRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$presetSearchRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef PresetSearchRepositoryRef = ProviderRef<PresetRepository>;
String _$paramSearchResultsHash() =>
    r'722ee860e62170a1a6a6ec38e660214b05bca480';

/// See also [paramSearchResults].
@ProviderFor(paramSearchResults)
final paramSearchResultsProvider =
    AutoDisposeFutureProvider<List<PresetCard>>.internal(
  paramSearchResults,
  name: r'paramSearchResultsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$paramSearchResultsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef ParamSearchResultsRef = AutoDisposeFutureProviderRef<List<PresetCard>>;
String _$paramSearchQueryNotifierHash() =>
    r'ccee77017da2ef0d3a072eb83d1b1c8fb67d5d78';

/// See also [ParamSearchQueryNotifier].
@ProviderFor(ParamSearchQueryNotifier)
final paramSearchQueryNotifierProvider = AutoDisposeNotifierProvider<
    ParamSearchQueryNotifier, ParamSearchQuery>.internal(
  ParamSearchQueryNotifier.new,
  name: r'paramSearchQueryNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$paramSearchQueryNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$ParamSearchQueryNotifier = AutoDisposeNotifier<ParamSearchQuery>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
