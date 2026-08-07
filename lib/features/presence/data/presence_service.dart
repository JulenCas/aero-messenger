import 'dart:async';

import 'package:aero_messenger/features/presence/domain/presence_status.dart';
import 'package:firebase_database/firebase_database.dart';

/// Publishes connection state while preserving the user's manual status.
class PresenceService {
  PresenceService(this.database);
  final FirebaseDatabase database;
  StreamSubscription<DatabaseEvent>? _connection;
  Future<void> start(String uid, PresenceStatus selected) async {
    await stop();
    final ref = database.ref('presence/$uid');
    _connection = database.ref('.info/connected').onValue.listen((event) async {
      if (event.snapshot.value != true) return;
      await ref.onDisconnect().update({
        'connected': false,
        'lastChanged': ServerValue.timestamp,
        'lastSeen': ServerValue.timestamp
      });
      await ref.update({
        'connected': selected != PresenceStatus.offline,
        'selectedStatus': selected.name,
        'lastChanged': ServerValue.timestamp
      });
    });
  }

  Future<void> select(String uid, PresenceStatus status) =>
      database.ref('presence/$uid').update({
        'connected': status != PresenceStatus.offline,
        'selectedStatus': status.name,
        'lastChanged': ServerValue.timestamp
      });
  Stream<PresenceStatus> watch(String uid) =>
      database.ref('presence/$uid').onValue.map((event) {
        final value = event.snapshot.value;
        if (value is! Map || value['connected'] != true)
          return PresenceStatus.offline;
        return PresenceStatus.fromValue(value['selectedStatus'] as String?);
      });
  Future<void> stop() async {
    await _connection?.cancel();
    _connection = null;
  }
}
