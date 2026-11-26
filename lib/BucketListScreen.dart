import 'package:flutter/material.dart';
import 'package:lab_work/GamesListScreen.dart';
import 'FlagImage.dart';

class BucketListScreen extends StatelessWidget {
  final List<Destination> savedDestinations;
  const BucketListScreen({super.key, required this.savedDestinations});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Bucket List'),
      ),
      body: ListView.builder(
        itemCount: savedDestinations.length,
        itemBuilder: (context, index) {
          final destination = savedDestinations[index];
          return ListTile(
            leading: FlagImage(url: destination.thumbnail),
            title: Text(destination.title),
            subtitle: Text(destination.genre),
          );
        },
      ),
    );
  }
}
