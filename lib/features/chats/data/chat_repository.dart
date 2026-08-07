import 'package:aero_messenger/core/utils/identifiers.dart';
import 'package:aero_messenger/features/chats/data/supabase_chat_membership_repository.dart';
import 'package:aero_messenger/features/messaging/domain/message.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

abstract interface class ChatRepository {
  Stream<QuerySnapshot<Map<String, dynamic>>> watchChats(String uid);
  Stream<List<ChatMessage>> watchMessages(String chatId);
  Future<String> openDirect(String me, String other);
  Future<void> send(ChatMessage message);
}

class FirebaseChatRepository implements ChatRepository {
  FirebaseChatRepository(this.db, {required this.supabaseMembership});

  final FirebaseFirestore db;
  final SupabaseChatMembershipRepository supabaseMembership;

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
      .map(
        (snapshot) => snapshot.docs
            .map((document) => ChatMessage.fromMap(document.data()))
            .toList(),
      );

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
      'lastReadAt': <String, dynamic>{},
    }, SetOptions(merge: true));
    await supabaseMembership.ensureSupabaseDirectChatMembership(me, other);
    return id;
  }

  @override
  Future<void> send(ChatMessage message) async {
    final batch = db.batch();
    final messageRef = db
        .collection('chats')
        .doc(message.chatId)
        .collection('messages')
        .doc(message.id);
    batch.set(messageRef, message.toMap());
    batch.update(db.collection('chats').doc(message.chatId), {
      'updatedAt': FieldValue.serverTimestamp(),
      'lastMessageAt': FieldValue.serverTimestamp(),
      'lastMessageText': message.text,
      'lastMessageType': message.type.name,
      'lastSenderId': message.senderId,
    });
    await batch.commit();
  }
}
