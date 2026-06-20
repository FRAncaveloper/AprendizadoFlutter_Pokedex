import 'package:dio/dio.dart';
import '../models/pokemon.dart';

class PokeApiRepository {
  final Dio _dio = Dio(BaseOptions(baseUrl: 'https://pokeapi.co/api/v2/'));

  Future<List<Pokemon>> getPokemonList({int limit = 20, int offset = 0}) async {
    try {
      final response = await _dio.get('pokemon', queryParameters: {
        'limit': limit,
        'offset': offset,
      });

      final List results = response.data['results'];
      return results.map((e) => Pokemon.fromListJson(e)).toList();
    } catch (e) {
      throw Exception('Failed to load pokemon list: $e');
    }
  }

  Future<Pokemon> getPokemonDetails(int id) async {
    try {
      final response = await _dio.get('pokemon/$id');
      return Pokemon.fromJsonDetails(response.data);
    } catch (e) {
      throw Exception('Failed to load pokemon details: $e');
    }
  }
}
