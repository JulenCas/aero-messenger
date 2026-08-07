import 'package:aero_messenger/core/utils/identifiers.dart';
import 'package:aero_messenger/features/messaging/domain/message.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

abstract interface class ChatRepository {
  Stream<QuerySnapshot<Map<String, dynamic>>> watchChats(String uid);
  Stream<List<ChatMessage>> watchMessages(String chatId);
  Future<String> openDirect(String me, String other);
  Future<void> send(ChatMessage message);
}

class FirebaseChatRepository implements ChatRepository {
  FirebaseChatRepository(this.db);
  final FirebaseFirestore db;
  @override
  Stream<QuerySnapshot<Map<String, dynamic>>> watchChats(String uid) => db
      .collection('chats')
      .where('memberIds', arrayContains: uid)
      .orderBy('lastMessageAt', descending: true)
      .snapshots();
  @override
  Stream<List<ChatMessage>> watchMessages(String id) => db
      .collection('chats')
      .doc(id)
      .collection('messages')
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((s) => s.docs.map((d) => ChatMessage.fromMap(d.data())).toList());
  @override
  Future<String> openDirect(String me, String other) async {
    final id = directChatId(me, other);
    await db.collection('chats').doc(id).set({
      'id': id,
      'type': 'direct',
      'memberIds': [me, other],
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'unreadCounts': {me: 0, other: 0},
      'lastReadAt': {}
    }, SetOptions(merge: true));
    return id;
  }

  @override
  Future<void> send(ChatMessage m) async {
    final batch = db.batch();
    final ref =
        db.collection('chats').doc(m.chatId).collection('messages').doc(m.id);
    batch.set(ref, m.toMap());
    batch.update(db.collection('chats').doc(m.chatId), {
      'updatedAt': FieldValue.serverTimestamp(),
      'lastMessageAt': FieldValue.serverTimestamp(),
      'lastMessageText': m.text,
      'lastMessageType': m.type.name,
      'lastSenderId': m.senderId
    });
    await batch.commit();
  }
}
