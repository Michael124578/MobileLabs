import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:lab_work/data/last_seen.dart';
import 'package:lab_work/ChatScreen.dart';

class BuddiesScreen extends StatelessWidget {
  const BuddiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buddies'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .orderBy('name')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('No gamers yet'));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              return _BuddyRow(
                docId: doc.id,
                name: data['name']?.toString() ?? 'Unknown',
                gameStyle: data['gameStyle']?.toString() ?? '',
                isMe: doc.id == currentUid,
              );
            },
          );
        },
      ),
    );
  }
}

class _BuddyRow extends StatelessWidget {
  final String docId;
  final String name;
  final String gameStyle;
  final bool isMe;

  const _BuddyRow({
    required this.docId,
    required this.name,
    required this.gameStyle,
    required this.isMe,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instance.ref('status/$docId').onValue,
      builder: (context, snapshot) {
        bool isOnline = false;
        int? lastSeenMillis;

        final raw = snapshot.data?.snapshot.value;
        if (raw is Map) {
          isOnline = raw['state'] == 'online';
          final ts = raw['lastSeen'];
          if (ts is int) {
            lastSeenMillis = ts;
          }
        }

        final statusLabel =
        isOnline ? 'Online' : 'Last seen ${lastSeenText(lastSeenMillis)}';

        return ListTile(
          leading: CircleAvatar(
            radius: 6,
            backgroundColor: isOnline ? Colors.green : Colors.grey,
          ),
          title: Text(isMe ? '$name (you)' : name),
          subtitle: Text('$gameStyle • $statusLabel'),
          onTap: isMe
              ? null
              : () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ChatScreen(
                  peerId: docId,
                  peerName: name,
                ),
              ),
            );
          },
        );
      },
    );
  }
}