import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/pokemon.dart';
import '../repositories/poke_api_repository.dart';

class PokemonProvider with ChangeNotifier {
  final PokeApiRepository _repository = PokeApiRepository();
  SharedPreferences? _prefs;

  List<Pokemon> _allPokemons = [];
  List<Pokemon> _pokemonList = [];
  List<Pokemon> get pokemonList => _pokemonList;

  List<String> _favoriteIds = [];
  List<String> get favoriteIds => _favoriteIds;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  int _selectedGeneration = 1;
  int get selectedGeneration => _selectedGeneration;

  PokemonProvider() {
    _initPrefs();
  }

  Future<void> _initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
    _favoriteIds = _prefs?.getStringList('favorites') ?? [];
    notifyListeners();
  }

  void toggleFavorite(int id) {
    final idStr = id.toString();
    if (_favoriteIds.contains(idStr)) {
      _favoriteIds.remove(idStr);
    } else {
      _favoriteIds.add(idStr);
    }
    _prefs?.setStringList('favorites', _favoriteIds);
    notifyListeners();
  }

  bool isFavorite(int id) {
    return _favoriteIds.contains(id.toString());
  }

  void setGeneration(int gen) {
    if (_selectedGeneration == gen) return;
    _selectedGeneration = gen;
    fetchPokemons();
  }

  Future<void> fetchPokemons() async {
    _isLoading = true;
    _allPokemons.clear();
    _pokemonList.clear();
    notifyListeners();

    try {
      int limitToFetch = _selectedGeneration == 1 ? 151 : 100;
      int offset = _selectedGeneration == 1 ? 0 : 151;

      _allPokemons = await _repository.getPokemonList(limit: limitToFetch, offset: offset);
      _pokemonList = List.from(_allPokemons);
    } catch (e) {
      print(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void searchPokemon(String query) {
    if (query.isEmpty) {
      _pokemonList = List.from(_allPokemons);
    } else {
      _pokemonList = _allPokemons.where((pokemon) {
        final nameMatches = pokemon.name.toLowerCase().contains(query.toLowerCase());
        final idMatches = pokemon.id.toString().contains(query);
        return nameMatches || idMatches;
      }).toList();
    }
    notifyListeners();
  }

  final Map<int, Pokemon> _pokemonDetailsCache = {};

  Future<Pokemon> getPokemonDetails(int id) async {
    if (_pokemonDetailsCache.containsKey(id)) {
      return _pokemonDetailsCache[id]!;
    }

    try {
      final details = await _repository.getPokemonDetails(id);
      _pokemonDetailsCache[id] = details;
      return details;
    } catch (e) {
      throw e;
    }
  }
}
