import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/pokemon_summary.dart';
import '../state/pokemon_list_notifier.dart';
import '../state/pokemon_list_state.dart';
import '../state/providers.dart';

/// Purely a UI layer: no HTTP calls, no pagination math, no mutable
/// business-state fields. The only local state this widget owns is
/// the [ScrollController] — that's ephemeral UI state (scroll
/// position), not app state, so it correctly stays local via
/// [ConsumerStatefulWidget] rather than living in the notifier.
class PokemonListPage extends ConsumerStatefulWidget {
  const PokemonListPage({super.key});

  @override
  ConsumerState<PokemonListPage> createState() => _PokemonListPageState();
}

class _PokemonListPageState extends ConsumerState<PokemonListPage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // Kick off the first page once, after the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(pokemonListProvider.notifier).loadNextPage();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final nearBottom = _scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300;
    if (nearBottom) {
      ref.read(pokemonListProvider.notifier).loadNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    // ref.watch subscribes this widget to PokemonListState changes.
    // Only this widget rebuilds when state changes — nothing above
    // it in the tree needs to know the list exists.
    final state = ref.watch(pokemonListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('PokéDex')),
      body: Column(
        children: [
          if (state.isOffline) const _OfflineBanner(),
          Expanded(child: _buildBody(state)),
        ],
      ),
    );
  }

  Widget _buildBody(PokemonListState state) {
    if (state.isInitialLoad) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.items.isEmpty && state.hasError) {
      return _ErrorState(
        message: state.errorMessage!,
        onRetry: () => ref.read(pokemonListProvider.notifier).loadNextPage(),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(pokemonListProvider.notifier).refresh(),
      child: GridView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.85,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        // No trailing loading tile once we're offline — there's
        // nothing more that loadNextPage can fetch until
        // connectivity is back.
        itemCount:
            state.items.length + (state.hasMore && !state.isOffline ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= state.items.length) {
            return const Center(child: CircularProgressIndicator());
          }
          return _PokemonCard(pokemon: state.items[index]);
        },
      ),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: scheme.errorContainer,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: Text(
        'Offline — showing cached Pokémon',
        textAlign: TextAlign.center,
        style: Theme.of(context)
            .textTheme
            .bodySmall
            ?.copyWith(color: scheme.onErrorContainer),
      ),
    );
  }
}

class _PokemonCard extends StatelessWidget {
  const _PokemonCard({required this.pokemon});

  final PokemonSummary pokemon;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: _PokemonSprite(pokemon: pokemon),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              '#${pokemon.id}  ${pokemon.displayName}',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}

/// Checks disk for a cached sprite before ever touching the network.
///
/// This is the "true offline" half of Option A: even a cold app
/// start with no connectivity at all can still render sprites that
/// were downloaded on a previous run, unlike `Image.network`'s own
/// cache, which doesn't survive an app restart.
class _PokemonSprite extends ConsumerStatefulWidget {
  const _PokemonSprite({required this.pokemon});

  final PokemonSummary pokemon;

  @override
  ConsumerState<_PokemonSprite> createState() => _PokemonSpriteState();
}

class _PokemonSpriteState extends ConsumerState<_PokemonSprite> {
  late Future<File?> _localFile;

  @override
  void initState() {
    super.initState();
    _localFile = _lookupLocalFile();
  }

  @override
  void didUpdateWidget(covariant _PokemonSprite oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pokemon.id != widget.pokemon.id) {
      _localFile = _lookupLocalFile();
    }
  }

  Future<File?> _lookupLocalFile() {
    return ref.read(pokemonImageCacheProvider).localFile(widget.pokemon.id);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<File?>(
      future: _localFile,
      builder: (context, snapshot) {
        final file = snapshot.data;
        if (file != null) {
          return Image.file(file, fit: BoxFit.contain);
        }

        if (snapshot.connectionState != ConnectionState.done) {
          // Disk check is fast, so this only shows for a frame or
          // two — it just avoids a flash of the network image on
          // the rare chance a local copy does turn up.
          return const SizedBox.shrink();
        }

        // No local copy: fall back to the network, and cache the
        // bytes to disk in the background so next time skips this
        // branch entirely.
        return Image.network(
          widget.pokemon.imageUrl,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) =>
              const Icon(Icons.catching_pokemon, size: 40),
          loadingBuilder: (context, child, progress) {
            if (progress == null) {
              ref
                  .read(pokemonImageCacheProvider)
                  .cache(widget.pokemon.id, widget.pokemon.imageUrl);
              return child;
            }
            return const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          },
        );
      },
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}