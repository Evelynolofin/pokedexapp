import '../models/pokemon_summary.dart';

/// Everything the Pokémon list screen needs to render itself.
///
/// Deliberately has zero Flutter or Riverpod imports: this class is
/// plain data and can be constructed and asserted on in a pure unit
/// test with no widget pumping required.
class PokemonListState {
  final List<PokemonSummary> items;
  final int offset;
  final bool isLoadingPage;
  final bool hasMore;
  final String? errorMessage;

  /// True once a page fetch has failed *and* we're still showing
  /// data (from a previous page, or seeded from the Hive cache on
  /// launch) instead of a blank error screen. Drives the banner in
  /// `PokemonListPage` and hides the "load more" spinner, since
  /// there's nothing further to fetch until connectivity returns.
  final bool isOffline;

  const PokemonListState({
    this.items = const [],
    this.offset = 0,
    this.isLoadingPage = false,
    this.hasMore = true,
    this.errorMessage,
    this.isOffline = false,
  });

  bool get isInitialLoad => items.isEmpty && isLoadingPage;
  bool get hasError => errorMessage != null;

  PokemonListState copyWith({
    List<PokemonSummary>? items,
    int? offset,
    bool? isLoadingPage,
    bool? hasMore,
    String? errorMessage,
    bool clearError = false,
    bool? isOffline,
  }) {
    return PokemonListState(
      items: items ?? this.items,
      offset: offset ?? this.offset,
      isLoadingPage: isLoadingPage ?? this.isLoadingPage,
      hasMore: hasMore ?? this.hasMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isOffline: isOffline ?? this.isOffline,
    );
  }
}