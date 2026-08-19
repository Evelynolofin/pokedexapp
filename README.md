# PokéDex — Dio + dart_mappable variant

Same Riverpod architecture as the previous refactor. Two things swapped:

| Layer | Was | Now |
|---|---|---|
| Networking | `http` | **`dio`** — timeouts via `BaseOptions`, a `LogInterceptor`, typed errors via `DioException.type` |
| JSON models | Manual `fromJson`/`toJson` | **`dart_mappable`** — `@MappableClass()` generates `fromMap`/`toMap`, `copyWith`, equality, `toString` |

Nothing in `state/` or `pages/` changed — that's the point of the repository/notifier split from the state-management refactor. Swapping the data layer's implementation didn't require touching the UI or the business-logic notifier at all.

## ⚠️ Required first step: generate the mapper file

`pokemon_summary.dart` has `part 'pokemon_summary.mapper.dart';` — that
file doesn't exist until you generate it. This sandbox has no Dart/Flutter
toolchain, so it couldn't be pre-built here. On your machine:

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

If you skip `build_runner`, the app won't compile — that's expected
for any codegen-based approach (`dart_mappable`, `freezed`,
`json_serializable` all work this way).

## What changed, file by file

**`pubspec.yaml`**
- Removed `http`
- Added `dio`, `dart_mappable` (runtime) and `build_runner`, `dart_mappable_builder` (dev — codegen only, not shipped in the app)

**`lib/models/pokemon_summary.dart`**
- `PokemonSummary` and `PokemonPage` are now `@MappableClass()` with the
  `...Mappable` mixin instead of hand-written `fromJson`/`toJson`
- The `id`/`imageUrl`/`displayName` getters are untouched — derived
  fields like these stay as plain Dart getters even with codegen;
  they aren't part of the JSON shape, so there's nothing for
  `dart_mappable` to generate for them

**`lib/repository/pokemon_repository.dart`**
- `Dio` instance configured with a `baseUrl` and `connectTimeout`/`receiveTimeout` once, instead of a bare timeout per call
- `LogInterceptor` logs every request/response centrally — this is the
  kind of cross-cutting concern (logging, auth headers, retry) that
  has no clean home in a plain `http` setup
- `DioException.type` is switched over to build a specific, readable
  message (`connectionTimeout` vs. `badResponse` vs. `connectionError`)
  rather than stringifying whatever `http` throws

## Why this combination (instructor preference)

- **`dio` over `http`**: interceptors, structured timeouts, and typed
  `DioException` variants pay off as soon as an app needs more than
  one endpoint, auth headers, or retry logic — all real needs even in
  a learning project once you add a detail screen or auth.
- **`dart_mappable` over `freezed`/`json_serializable`**: comparable
  ergonomics (`copyWith`, equality, JSON) to `freezed`, generally
  faster incremental builds, and less annotation ceremony for simple
  data classes like these.

## Testing note

Because `PokemonRepository` takes an injectable `Dio` in its
constructor, tests can pass a `Dio` configured with `DioAdapter` (from
`http_mock_adapter`) or a hand-rolled `Interceptor` that returns
canned responses — no real network call needed, same principle as
overriding `pokemonRepositoryProvider` in the Riverpod tests.
