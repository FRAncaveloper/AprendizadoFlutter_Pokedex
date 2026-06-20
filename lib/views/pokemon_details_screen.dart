import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/pokemon.dart';
import '../viewmodels/pokemon_provider.dart';

class PokemonDetailsScreen extends StatefulWidget {
  final Pokemon pokemon;
  final Color backgroundColor;

  const PokemonDetailsScreen({
    Key? key,
    required this.pokemon,
    required this.backgroundColor,
  }) : super(key: key);

  @override
  State<PokemonDetailsScreen> createState() => _PokemonDetailsScreenState();
}

class _PokemonDetailsScreenState extends State<PokemonDetailsScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  void _playCry(String url) async {
    if (url.isNotEmpty) {
      try {
        await _audioPlayer.play(UrlSource(url));
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Não foi possível tocar o áudio.')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(color: Colors.white),
        actions: [
          Consumer<PokemonProvider>(
            builder: (context, provider, child) {
              final isFavorite = provider.isFavorite(widget.pokemon.id);
              return IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: Colors.white,
                  size: 30,
                ),
                onPressed: () {
                  provider.toggleFavorite(widget.pokemon.id);
                },
              );
            },
          )
        ],
      ),
      body: FutureBuilder<Pokemon>(
        future: context.read<PokemonProvider>().getPokemonDetails(widget.pokemon.id),
        builder: (context, snapshot) {
          final details = snapshot.data ?? widget.pokemon;
          
          return Column(
            children: [
              Expanded(
                flex: 3,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      top: 10,
                      child: Text(
                        '#${details.id.toString().padLeft(3, '0')}',
                        style: TextStyle(
                          fontSize: 100,
                          fontWeight: FontWeight.w900,
                          color: Colors.white.withOpacity(0.2),
                        ),
                      ),
                    ),
                    Hero(
                      tag: 'pokemon_${details.id}',
                      child: CachedNetworkImage(
                        imageUrl: details.imageUrl,
                        height: 220,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 5,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(40),
                      topRight: Radius.circular(40),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              details.name.toUpperCase(),
                              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                            ),
                            if (details.cryUrl.isNotEmpty) ...[
                              SizedBox(width: 10),
                              IconButton(
                                icon: Icon(Icons.volume_up, color: widget.backgroundColor, size: 30),
                                onPressed: () => _playCry(details.cryUrl),
                              ),
                            ]
                          ],
                        ),
                        SizedBox(height: 15),
                        if (details.types.isNotEmpty)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: details.types.map((type) {
                              return Container(
                                margin: EdgeInsets.symmetric(horizontal: 5),
                                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: widget.backgroundColor.withOpacity(0.8),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  type.toUpperCase(),
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              );
                            }).toList(),
                          ),
                        SizedBox(height: 30),
                        if (snapshot.connectionState == ConnectionState.waiting)
                          CircularProgressIndicator(color: widget.backgroundColor)
                        else ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildInfoColumn('Weight', '${details.weight / 10} kg'),
                              _buildInfoColumn('Height', '${details.height / 10} m'),
                            ],
                          ),
                          SizedBox(height: 30),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text('Base Stats', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          ),
                          SizedBox(height: 15),
                          Expanded(
                            child: ListView(
                              physics: BouncingScrollPhysics(),
                              children: details.stats.entries.map((e) {
                                return _buildStatRow(e.key, e.value, widget.backgroundColor);
                              }).toList(),
                            ),
                          ),
                        ]
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoColumn(String title, String value) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        SizedBox(height: 5),
        Text(title, style: TextStyle(color: Colors.grey, fontSize: 14)),
      ],
    );
  }

  Widget _buildStatRow(String statName, int statValue, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(statName.toUpperCase(), style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            flex: 1,
            child: Text(statValue.toString(), style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(
            flex: 5,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: statValue / 100,
                backgroundColor: Colors.grey.shade200,
                color: color,
                minHeight: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
