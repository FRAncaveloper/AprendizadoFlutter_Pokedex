import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/pokemon_provider.dart';
import '../widgets/pokemon_card.dart';
import '../core/constants/app_colors.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<PokemonProvider>().fetchPokemons());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pokedexGrey,
      appBar: AppBar(
        backgroundColor: AppColors.pokedexRed,
        title: Row(
          children: [
            Icon(Icons.catching_pokemon, size: 30, color: Colors.white),
            SizedBox(width: 10),
            Text(
              'Pokédex',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.white),
            ),
          ],
        ),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(130), // Increased height for search bar
          child: Container(
            color: AppColors.pokedexRed,
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              children: [
                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      context.read<PokemonProvider>().searchPokemon(value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Buscar Pokemon ou ID...',
                      prefixIcon: Icon(Icons.search, color: AppColors.pokedexRed),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    ),
                  ),
                ),
                SizedBox(height: 15),
                // Generation Tabs
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildGenButton(context, 'Gen 1', 1),
                    SizedBox(width: 20),
                    _buildGenButton(context, 'Gen 2', 2),
                  ],
                ),
                SizedBox(height: 5),
              ],
            ),
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
        ),
      ),
      body: Consumer<PokemonProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return Center(child: CircularProgressIndicator(color: AppColors.pokedexRed));
          }

          if (provider.pokemonList.isEmpty) {
            return Center(child: Text('Nenhum Pokemon encontrado.'));
          }

          return GridView.builder(
            padding: EdgeInsets.all(12),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.85,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: provider.pokemonList.length,
            itemBuilder: (context, index) {
              final pokemon = provider.pokemonList[index];
              return PokemonCard(pokemon: pokemon);
            },
          );
        },
      ),
    );
  }

  Widget _buildGenButton(BuildContext context, String title, int gen) {
    final provider = context.watch<PokemonProvider>();
    final isSelected = provider.selectedGeneration == gen;

    return GestureDetector(
      onTap: () {
        // Clear search when switching gen
        _searchController.clear();
        context.read<PokemonProvider>().setGeneration(gen);
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? AppColors.pokedexRed : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
