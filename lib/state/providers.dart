import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../local/pokemon_image_cache.dart';
import '../local/pokemon_local_cache.dart';
import '../repository/pokemon_repository.dart';

/// Provides a single shared [PokemonRepository] instance.
final pokemonRepositoryProvider = Provider<PokemonRepository>((ref) {
  final repository = PokemonRepository();
  ref.onDispose(repository.dispose);
  return repository;
});

/// Overridden in `main()` with an already-`open()`ed instance.
///
/// Unlike [pokemonRepositoryProvider], this can't just construct and
/// open itself lazily on first read: [PokemonLocalCache.open] is
/// async, but [PokemonListNotifier.build] needs to read the cache
/// *synchronously* so the very first frame can already show cached
/// data. Opening the box before `runApp` and overriding this
/// provider with the ready instance is what makes that possible.
final pokemonLocalCacheProvider = Provider<PokemonLocalCache>((ref) {
  throw UnimplementedError(
    'pokemonLocalCacheProvider must be overridden in main() after '
    'PokemonLocalCache.open() has been awaited.',
  );
});

/// Provides a single shared [PokemonImageCache] instance for sprite
/// disk caching (Option A).
final pokemonImageCacheProvider = Provider<PokemonImageCache>((ref) {
  return PokemonImageCache();
});