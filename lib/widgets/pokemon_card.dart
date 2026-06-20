import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:provider/provider.dart';
import '../models/pokemon.dart';
import '../views/pokemon_details_screen.dart';
import '../viewmodels/pokemon_provider.dart';

class PokemonCard extends StatefulWidget {
  final Pokemon pokemon;

  const PokemonCard({Key? key, required this.pokemon}) : super(key: key);

  @override
  _PokemonCardState createState() => _PokemonCardState();
}

class _PokemonCardState extends State<PokemonCard> {
  Color _cardColor = Colors.grey.shade400;

  @override
  void initState() {
    super.initState();
    _updatePalette();
  }

  Future<void> _updatePalette() async {
    try {
      final PaletteGenerator paletteGenerator = await PaletteGenerator.fromImageProvider(
        CachedNetworkImageProvider(widget.pokemon.imageUrl),
      );
      if (paletteGenerator.dominantColor != null && mounted) {
        setState(() {
          _cardColor = paletteGenerator.dominantColor!.color.withOpacity(0.9);
        });
      }
    } catch (e) {
      // Ignore palette generation errors
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PokemonDetailsScreen(
              pokemon: widget.pokemon,
              backgroundColor: _cardColor,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 5,
              offset: Offset(2, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              bottom: -15,
              right: -15,
              child: Opacity(
                opacity: 0.15,
                child: Icon(
                  Icons.catching_pokemon,
                  size: 110,
                  color: Colors.white,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.pokemon.name.toUpperCase(),
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            shadows: [Shadow(color: Colors.black26, blurRadius: 2)],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Consumer<PokemonProvider>(
                        builder: (context, provider, child) {
                          if (provider.isFavorite(widget.pokemon.id)) {
                            return Icon(Icons.favorite, color: Colors.white, size: 20);
                          }
                          return SizedBox.shrink();
                        },
                      ),
                    ],
                  ),
                  Text(
                    '#${widget.pokemon.id.toString().padLeft(3, '0')}',
                    style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
                  ),
                  Expanded(
                    child: Center(
                      child: Hero(
                        tag: 'pokemon_${widget.pokemon.id}',
                        child: CachedNetworkImage(
                          imageUrl: widget.pokemon.imageUrl,
                          placeholder: (context, url) => CircularProgressIndicator(color: Colors.white),
                          errorWidget: (context, url, error) => Icon(Icons.error, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
