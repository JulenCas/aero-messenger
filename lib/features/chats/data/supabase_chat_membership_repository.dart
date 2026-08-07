
import 'package:aero_messenger/features/chats/domain/direct_chat_membership.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Mirrors only direct-chat membership needed by Supabase Storage RLS.
class SupabaseChatMembershipRepository {
  const SupabaseChatMembershipRepository(this._client, this._firebaseAuth);

  final SupabaseClient _client;
  final FirebaseAuth _firebaseAuth;

  Future<void> ensureSupabaseDirectChatMembership(
    String firstUid,
    String secondUid,
  ) async {
    final currentUid = _firebaseAuth.currentUser?.uid;
    if (currentUid == null ||
        (currentUid != firstUid && currentUid != secondUid)) {
      throw StateError('Authenticated user must be a chat member');
    }
    final membership = DirectChatMembership.fromUnordered(firstUid, secondUid);
    await _client.rpc<void>(
      'ensure_direct_chat',
      params: membership.toRpcParameters(),
    );
  }
}
