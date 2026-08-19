import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../local/pokemon_local_cache.dart';
import '../repository/pokemon_repository.dart';
import 'pokemon_list_state.dart';
import 'providers.dart';

/// All pagination business logic for the Pokémon list, completely
/// independent of any widget.
///
/// Still no `import 'package:flutter/material.dart'` — testable by
/// constructing a [ProviderContainer], overriding
/// [pokemonRepositoryProvider] with a fake and
/// [pokemonLocalCacheProvider] with an opened in-memory Hive box.
class PokemonListNotifier extends Notifier<PokemonListState> {
  static const _pageSize = 20;
  late final PokemonRepository _repository;
  late final PokemonLocalCache _localCache;

  @override
  PokemonListState build() {
    _repository = ref.watch(pokemonRepositoryProvider);
    _localCache = ref.watch(pokemonLocalCacheProvider);

    // Seed from whatever was cached on a previous run, so the very
    // first frame — before the network call in loadNextPage even
    // resolves — can already show something. The cache's `open()`
    // was awaited in main(), so this read is synchronous.
    final cached = _localCache.readSnapshot();
    if (cached == null) return const PokemonListState();

    return PokemonListState(
      items: cached.items,
      offset: cached.offset,
      hasMore: cached.hasMore,
    );
  }

  Future<void> loadNextPage() async {
    if (state.isLoadingPage || !state.hasMore) return;

    state = state.copyWith(isLoadingPage: true, clearError: true);

    try {
      final page = await _repository.fetchPage(
        offset: state.offset,
        limit: _pageSize,
      );
      final updatedItems = [...state.items, ...page.results];
      final updatedOffset = state.offset + _pageSize;
      final updatedHasMore = page.next != null;

      state = state.copyWith(
        items: updatedItems,
        offset: updatedOffset,
        hasMore: updatedHasMore,
        isLoadingPage: false,
        isOffline: false,
      );

      // Persist after the state update so a slow disk write never
      // blocks the UI from showing the freshly fetched page.
      unawaited(
        _localCache.writeSnapshot(
          PokemonCacheSnapshot(
            items: updatedItems,
            offset: updatedOffset,
            hasMore: updatedHasMore,
          ),
        ),
      );
    } on PokemonRepositoryException catch (e) {
      // If we already have items — whether from a previous page or
      // seeded from the cache in build() — a failed fetch shouldn't
      // wipe the grid. Show the offline banner and let the user keep
      // browsing what's already loaded instead of a blank error.
      state = state.copyWith(
        isLoadingPage: false,
        errorMessage: e.message,
        isOffline: state.items.isNotEmpty,
      );
    }
  }

  Future<void> refresh() async {
    state = const PokemonListState();
    await loadNextPage();
  }
}

/// The single entry point the UI uses to read/trigger list state.
final pokemonListProvider =
    NotifierProvider<PokemonListNotifier, PokemonListState>(
  PokemonListNotifier.new,
);