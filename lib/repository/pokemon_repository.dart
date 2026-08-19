import 'package:dio/dio.dart';

import '../models/pokemon_summary.dart';

/// Thrown for any failure talking to the API, so the UI/state layer
/// only ever has to handle one exception type instead of unpacking
/// DioException itself.
class PokemonRepositoryException implements Exception {
  final String message;
  PokemonRepositoryException(this.message);

  @override
  String toString() => message;
}

class PokemonRepository {
  PokemonRepository({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://pokeapi.co/api/v2',
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ),
            ) {
    // Centralized logging for every request this repository makes —
    // this is the kind of cross-cutting concern that has no natural
    // home in a setState/http version and is one of the main reasons
    // to reach for dio.
    _dio.interceptors.add(
      LogInterceptor(requestBody: false, responseBody: false),
    );
  }

  final Dio _dio;

  /// Fetches one page of results. [offset] and [limit] map directly
  /// onto PokeAPI's query parameters.
  Future<PokemonPage> fetchPage({int offset = 0, int limit = 20}) async {
    try {
      final response = await _dio.get(
        '/pokemon',
        queryParameters: {'offset': offset, 'limit': limit},
      );
      return PokemonPageMapper.fromMap(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw PokemonRepositoryException(_messageFor(e));
    } catch (e) {
      throw PokemonRepositoryException('Could not parse PokeAPI response: $e');
    }
  }

  String _messageFor(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return 'PokeAPI took too long to respond.';
      case DioExceptionType.badResponse:
        return 'PokeAPI returned ${e.response?.statusCode}.';
      case DioExceptionType.connectionError:
        return 'Could not reach PokeAPI. Check your connection.';
      default:
        return 'Network error: ${e.message}';
    }
  }

  void dispose() => _dio.close();
}
