import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class PresenceService {
  static StreamSubscription<DatabaseEvent>? _connSub;
  static DatabaseReference? _userStatusRef;

  static void start() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _connSub?.cancel();
    final ref = FirebaseDatabase.instance.ref('status/${user.uid}');
    _userStatusRef = ref;

    _connSub = FirebaseDatabase.instance
        .ref('.info/connected')
        .onValue
        .listen((event) async {
      final connected = event.snapshot.value as bool? ?? false;
      if (!connected) return;

      // 1. Register onDisconnect FIRST
      await ref.onDisconnect().set({
        'state': 'offline',
        'lastSeen': ServerValue.timestamp,
      });

      // 2. ONLY THEN write online state
      await setOnline();
    });
  }

  static Future<void> setOnline() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await FirebaseDatabase.instance.ref('status/$uid').set({
      'state': 'online',
      'lastSeen': ServerValue.timestamp,
    });
  }

  static Future<void> setOffline() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await FirebaseDatabase.instance.ref('status/$uid').set({
      'state': 'offline',
      'lastSeen': ServerValue.timestamp,
    });
  }

  static Future<void> stop() async {
    await _connSub?.cancel();
    _connSub = null;
    await _userStatusRef?.onDisconnect().cancel();
    await setOffline();
    _userStatusRef = null;
  }
}