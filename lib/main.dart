import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'local/pokemon_local_cache.dart';
import 'pages/pokemon_list_page.dart';
import 'state/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // The Hive box has to be open before any provider can read from it
  // synchronously (see pokemonLocalCacheProvider / notifier.build),
  // so that happens once here rather than lazily inside a provider.
  await Hive.initFlutter();
  final localCache = PokemonLocalCache();
  await localCache.open();

  runApp(
    ProviderScope(
      overrides: [
        pokemonLocalCacheProvider.overrideWithValue(localCache),
      ],
      child: const PokedexApp(),
    ),
  );
}

class PokedexApp extends StatelessWidget {
  const PokedexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PokéDex',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
        useMaterial3: true,
      ),
      home: const PokemonListPage(),
    );
  }
}