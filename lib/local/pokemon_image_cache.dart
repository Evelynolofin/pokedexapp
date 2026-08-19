import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

/// Caches sprite images as raw bytes on disk, independent of
/// whatever in-memory cache `Image.network` uses internally.
///
/// This is the piece that makes the grid genuinely usable with the
/// radio off: `Image.network`'s cache is tied to the widget tree's
/// `ImageCache` and doesn't survive an app restart. Writing bytes to
/// `path_provider`'s app-documents directory does.
class PokemonImageCache {
  PokemonImageCache({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;
  Directory? _spritesDir;

  Future<Directory> _dir() async {
    final cached = _spritesDir;
    if (cached != null) return cached;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/pokemon_sprites');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return _spritesDir = dir;
  }

  Future<File> _fileFor(int id) async {
    final dir = await _dir();
    return File('${dir.path}/$id.png');
  }

  /// The local file for [id], if it's already been downloaded.
  /// Never touches the network.
  Future<File?> localFile(int id) async {
    final file = await _fileFor(id);
    return file.existsSync() ? file : null;
  }

  /// Downloads the sprite at [url] and writes it to disk under [id].
  /// Safe to call speculatively — failures (offline, 404, etc.) are
  /// swallowed, since this only ever runs as a "nice to have next
  /// time" step after `Image.network` has already rendered the
  /// sprite once.
  Future<void> cache(int id, String url) async {
    try {
      final file = await _fileFor(id);
      if (file.existsSync()) return;
      final response = await _dio.get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = response.data;
      if (bytes == null) return;
      await file.writeAsBytes(bytes, flush: true);
    } catch (_) {
      // Best effort — the network image already rendered; we just
      // don't get the offline copy this time around.
    }
  }
}