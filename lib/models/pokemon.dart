class Pokemon {
  final int id;
  final String name;
  final String imageUrl;
  final String cryUrl;
  final List<String> types;
  final Map<String, int> stats;
  final int height;
  final int weight;

  Pokemon({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.cryUrl = '',
    this.types = const [],
    this.stats = const {},
    this.height = 0,
    this.weight = 0,
  });

  factory Pokemon.fromListJson(Map<String, dynamic> json) {
    final url = json['url'] as String;
    final idStr = url.split('/').where((e) => e.isNotEmpty).last;
    final id = int.parse(idStr);

    return Pokemon(
      id: id,
      name: json['name'],
      imageUrl: 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png',
      cryUrl: 'https://play.pokemonshowdown.com/audio/cries/${json['name']}.mp3',
    );
  }

  factory Pokemon.fromJsonDetails(Map<String, dynamic> json) {
    final types = (json['types'] as List).map((t) => t['type']['name'] as String).toList();
    final stats = <String, int>{};
    for (var s in json['stats']) {
      stats[s['stat']['name']] = s['base_stat'] as int;
    }

    return Pokemon(
      id: json['id'],
      name: json['name'],
      imageUrl: json['sprites']['other']['official-artwork']['front_default'] ?? '',
      cryUrl: 'https://play.pokemonshowdown.com/audio/cries/${json['name']}.mp3',
      types: types,
      stats: stats,
      height: json['height'],
      weight: json['weight'],
    );
  }
}
