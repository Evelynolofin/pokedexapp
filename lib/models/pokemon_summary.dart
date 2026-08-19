import 'package:dart_mappable/dart_mappable.dart';

part 'pokemon_summary.mapper.dart';

/// A single entry from the PokeAPI list endpoint.
///
/// The list endpoint (`GET /pokemon?offset=&limit=`) only returns a
/// `name` and a `url` for each item — the url points to a detail
/// endpoint with the full data. For a list screen we don't need the
/// full detail call: the numeric id (and therefore the sprite image)
/// can be derived directly from the url.
///
/// `@MappableClass()` generates `fromJson`/`toJson`, `copyWith`,
/// value equality, and `toString` via the `PokemonSummaryMappable`
/// mixin — none of that is hand-written below.
@MappableClass()
class PokemonSummary with PokemonSummaryMappable {
  final String name;
  final String url;

  const PokemonSummary({required this.name, required this.url});

  /// Extracts the numeric id from a url like
  /// "https://pokeapi.co/api/v2/pokemon/25/" -> 25
  int get id {
    final segments = url.split('/')..removeWhere((s) => s.isEmpty);
    return int.parse(segments.last);
  }

  String get imageUrl =>
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$id.png';

  String get displayName =>
      name.isEmpty ? name : '${name[0].toUpperCase()}${name.substring(1)}';
}

/// The paginated envelope PokeAPI wraps list results in.
@MappableClass()
class PokemonPage with PokemonPageMappable {
  final int count;
  final String? next;
  final String? previous;
  final List<PokemonSummary> results;

  const PokemonPage({
    required this.count,
    required this.next,
    required this.previous,
    required this.results,
  });
}
