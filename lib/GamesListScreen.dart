import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lab_work/FlagImage.dart';
import 'package:lab_work/BucketListScreen.dart';
import 'package:lab_work/ProfileScreen.dart';
import 'package:lab_work/BuddiesScreen.dart';
import 'package:lab_work/calibration_store.dart';
import 'package:lab_work/GameSpotsScreen.dart';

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

  factory Destination.fromJson(Map<String, dynamic> json) {
    return Destination(
      title: json['title'],
      shortDescription: json['short_description'],
      thumbnail: json['thumbnail'],
      gameUrl: json['game_url'],
      genre: json['genre'],
      platform: json['platform'],
      publisher: json['publisher'],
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

  StreamSubscription<AccelerometerEvent>? _shakeSub;
  List<double> _offsets = [0.0, 0.0, 0.0];
  static const double _shakeThreshold = 5.0;
  DateTime _lastShake = DateTime.fromMillisecondsSinceEpoch(0);
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
    fetchDestinations();
    _initShakeDetection();
  }

  Future<void> _initShakeDetection() async {
    final loaded = await CalibrationStore.load();
    if (!mounted) return;
    _offsets = loaded;

    _shakeSub = accelerometerEventStream().listen(
          (event) {
        if (!mounted || _dialogOpen) return;
        if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
        if (games.isEmpty) return;

        final x = event.x - _offsets[0];
        final y = event.y - _offsets[1];
        final z = event.z - _offsets[2];
        final totalForce = sqrt(x * x + y * y + z * z);

        if ((totalForce - 9.81).abs() > _shakeThreshold) {
          final now = DateTime.now();
          if (now.difference(_lastShake) < const Duration(seconds: 1)) return;
          _lastShake = now;
          _showRandomGameDialog();
        }
      },
      onError: (error) {
        debugPrint('Accelerometer unavailable: $error');
      },
    );
  }

  Future<void> _showRandomGameDialog() async {
    if (games.isEmpty || _dialogOpen) return;

    _dialogOpen = true;
    final random = Random();
    Destination picked = games[random.nextInt(games.length)];

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Random Game Pick'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FlagImage(url: picked.thumbnail, width: 140),
                  const SizedBox(height: 12),
                  Text(
                    picked.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setDialogState(() {
                      picked = games[random.nextInt(games.length)];
                    });
                  },
                  child: const Text('Shake again'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (!favoriteNames.contains(picked.title)) {
                      await _toggleFavorite(picked.title);
                    }
                    if (dialogContext.mounted) {
                      Navigator.of(dialogContext).pop();
                    }
                  },
                  child: const Text('Save to Bucket List'),
                ),
              ],
            );
          },
        );
      },
    );

    _dialogOpen = false;
  }

  @override
  void dispose() {
    _shakeSub?.cancel();
    super.dispose();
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

      if (!mounted) return;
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
        title: const Text('Explore Games'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sports_esports),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const GameSpotsScreen(),
                ),
              );
            },
          ),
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
            icon: const Icon(Icons.bookmark),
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
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
              final reloaded = await CalibrationStore.load();
              if (!mounted) return;
              setState(() {
                _offsets = reloaded;
              });
            },
          ),
        ],
      ),
      body: games.isEmpty
          ? const Center(child: CircularProgressIndicator())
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
          return const Divider();
        },
      ),
    );
  }
}