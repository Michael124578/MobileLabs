import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:lab_work/FlagImage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lab_work/BucketListScreen.dart';
import 'package:lab_work/ProfileScreen.dart';
import 'package:lab_work/BuddiesScreen.dart';

// List<Map<String, String>> games = [
//   {'name': 'Apex Legends', 'category': 'Battle Royale'},
//   {'name': 'Counter-Strike: Global Offensive', 'category': 'FPS'},
//   {'name': 'Dota 2', 'category': 'MOBA'},
//   {'name': 'Fortnite', 'category': 'Battle Royale'},
//   {'name': 'Grand Theft Auto V', 'category': 'Open World'},
//   {'name': 'Hearthstone', 'category': 'Card Game'},
//   {'name': 'League of Legends', 'category': 'MOBA'},
//   {'name': 'Overwatch', 'category': 'FPS'},
//   {'name': 'PlayerUnknown\'s Battlegrounds', 'category': 'Battle Royale'},
//   {'name': 'Rainbow Six Siege', 'category': 'FPS'},
//   {'name': 'Rust', 'category': 'Survival'},
//   {'name': 'Valorant', 'category': 'FPS'},
//   {'name': 'World of Warcraft', 'category': 'MMORPG'},
// ];

class Destination {
  final String title;
  final String shortDescription;
  final String thumbnail;
  final String gameUrl;
  final String genre;
  final String platform;
  final String publisher;

  Destination({
    required this.title,
    required this.shortDescription,
    required this.thumbnail,
    required this.gameUrl,
    required this.genre,
    required this.platform,
    required this.publisher,
  });

  factory Destination.fromJson(Map<String, dynamic> json){
    return Destination(
        title: json['title'],
        shortDescription: json['short_description'],
        thumbnail: json['thumbnail'],
        gameUrl: json['game_url'],
        genre: json['genre'],
        platform: json['platform'],
        publisher: json['publisher']
    );
  }

  Map<String, String> toMap() {
    return {
      'title': title,
      'short_description': shortDescription,
      'thumbnail': thumbnail,
      'game_url': gameUrl,
      'genre': genre,
      'platform': platform,
      'publisher': publisher,
    };
  }

  factory Destination.fromMap(Map<String, String> map) {
    return Destination(
      title: map['title'] ?? '',
      shortDescription: map['short_description'] ?? '',
      thumbnail: map['thumbnail'] ?? '',
      gameUrl: map['game_url'] ?? '',
      genre: map['genre'] ?? '',
      platform: map['platform'] ?? '',
      publisher: map['publisher'] ?? '',
    );
  }
}

class GamesListScreen extends StatefulWidget {
  const GamesListScreen({super.key});

  @override
  State<GamesListScreen> createState() => _GamesListScreenState();
}

class _GamesListScreenState extends State<GamesListScreen> {
  List<Destination> games = [];
  Set<String> favoriteNames = {};

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  static const _favKey = 'favorite_destinations';

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadFavorites();
    fetchDestinations();
  }

  Future<void> _loadFavorites() async {
    final savedFavorites = await _prefs.getStringList(_favKey);

    if (!mounted) return;

    setState(() {
      favoriteNames = (savedFavorites ?? []).toSet();
    });
  }

  Future<void> fetchDestinations() async {
    try {
      final response = await Dio().get(
        'https://www.freetogame.com/api/games',
      );

      final List data = response.data;

      setState(() {
        games = data
            .map((element) => Destination.fromJson(
          element as Map<String, dynamic>,
        ))
            .toList();
      });
    } catch (error) {
      print(error);
    }
  }

  Future<void> _toggleFavorite(String name) async {
    setState(() {
      if (favoriteNames.contains(name)) {
        favoriteNames.remove(name);
      } else {
        favoriteNames.add(name);
      }
    });

    await _prefs.setStringList(
      _favKey,
      favoriteNames.toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Explore Games'),
          actions: [
            IconButton(
              icon: const Icon(Icons.groups),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const BuddiesScreen(),
                  ),
                );
              },
            ),
            IconButton(
              icon: Icon(Icons.bookmark),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BucketListScreen(
                      savedDestinations: games
                          .where((destination) =>
                      favoriteNames.contains(destination.title))
                          .toList(),
                    ),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.person),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfileScreen(),
                  ),
                );
              },
            ),
          ],
      ),
      body: games.isEmpty
          ? Center(child: CircularProgressIndicator())
          : ListView.separated(
              itemCount: games.length,
              itemBuilder: (context, index) {

                final destination = games[index];
                final isFavorite = favoriteNames.contains(destination.title);

                return ListTile(
                  leading: FlagImage(url: destination.thumbnail),
                  title: Text(destination.title),
                  subtitle: Text(destination.genre),
                  trailing: IconButton(
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : Colors.grey,
                    ),
                    onPressed: () {
                      _toggleFavorite(destination.title);
                    },
                  ),
                );
              },
              separatorBuilder: (context, index) {
                return Divider();
              },
          ),
    );
  }
}
