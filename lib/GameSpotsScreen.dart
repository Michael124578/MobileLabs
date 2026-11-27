import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class GameSpot {
  final String name;
  final double lat;
  final double lng;

  const GameSpot({
    required this.name,
    required this.lat,
    required this.lng,
  });
}

const List<GameSpot> nearbyGameSpots = [
  GameSpot(
    name: 'Anubis Gaming Lounge - Korba',
    lat: 30.0886,
    lng: 31.3292,
  ),
  GameSpot(
    name: 'PlayStation Arena - Roxy',
    lat: 30.0924,
    lng: 31.3189,
  ),
  GameSpot(
    name: 'CyberZone Esports - Merghany',
    lat: 30.0861,
    lng: 31.3358,
  ),
  GameSpot(
    name: 'GG Gaming Hub - Ard El Golf',
    lat: 30.0825,
    lng: 31.3415,
  ),
];

class GameSpotsScreen extends StatefulWidget {
  const GameSpotsScreen({super.key});

  @override
  State<GameSpotsScreen> createState() => _GameSpotsScreenState();
}

class _GameSpotsScreenState extends State<GameSpotsScreen> {
  Position? _position;
  String? _error;
  bool _approximate = false;
  bool _serviceDisabled = false;
  bool _permanentlyDenied = false;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
        'Location permissions are permanently denied, we cannot request permissions.',
      );
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  Future<void> _loadLocation() async {
    setState(() {
      _position = null;
      _error = null;
      _approximate = false;
      _serviceDisabled = false;
      _permanentlyDenied = false;
    });

    try {
      final pos = await _determinePosition();
      final status = await Geolocator.getLocationAccuracy();

      if (!mounted) return;
      setState(() {
        _position = pos;
        _approximate = status == LocationAccuracyStatus.reduced;
      });
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _error = 'Location request timed out after 15 seconds. Try again.';
      });
    } catch (e) {
      final msg = e.toString();
      if (!mounted) return;
      setState(() {
        _error = msg;
        _serviceDisabled = msg.contains('disabled');
        _permanentlyDenied = msg.contains('permanently denied');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gaming Lounges'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_position == null && _error == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      final showOpenSettings = _serviceDisabled || _permanentlyDenied;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadLocation,
                child: const Text('Try again'),
              ),
              if (showOpenSettings) ...[
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () async {
                    if (_serviceDisabled) {
                      await Geolocator.openLocationSettings();
                    } else {
                      await Geolocator.openAppSettings();
                    }
                  },
                  child: const Text('Open settings'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final pos = _position!;
    final sortedSpots = nearbyGameSpots.map((spot) {
      final meters = Geolocator.distanceBetween(
        pos.latitude,
        pos.longitude,
        spot.lat,
        spot.lng,
      );
      return (spot: spot, meters: meters);
    }).toList()
      ..sort((a, b) => a.meters.compareTo(b.meters));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'GPS Accuracy: ±${pos.accuracy.toStringAsFixed(0)} m',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        if (_approximate)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.amber.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'Approximate location is enabled — Check In needs Precise location.',
              style: TextStyle(color: Colors.black87),
            ),
          ),
        const Divider(),
        Expanded(
          child: ListView.separated(
            itemCount: sortedSpots.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final item = sortedSpots[index];
              final km = item.meters / 1000.0;
              final canCheckIn = item.meters <= 100.0;

              return ListTile(
                leading: const Icon(Icons.sports_esports),
                title: Text(item.spot.name),
                subtitle: Text('${km.toStringAsFixed(2)} km away'),
                trailing: ElevatedButton(
                  onPressed: canCheckIn
                      ? () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Checked in at ${item.spot.name}!'),
                      ),
                    );
                  }
                      : null,
                  child: const Text('Check In'),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}