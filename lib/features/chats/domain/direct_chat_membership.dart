import 'package:aero_messenger/core/utils/identifiers.dart';

class DirectChatMembership {
  DirectChatMembership.fromUnordered(String firstUid, String secondUid)
      : assert(firstUid != secondUid),
        members = ([firstUid, secondUid]..sort()) {
    if (firstUid.isEmpty || secondUid.isEmpty) {
      throw ArgumentError('Firebase UIDs cannot be empty');
    }
  }

  final List<String> members;
  String get memberA => members.first;
  String get memberB => members.last;
  String get chatId => directChatId(memberA, memberB);

  Map<String, String> toRpcParameters() => {
        'requested_chat_id': chatId,
        'requested_member_a': memberA,
        'requested_member_b': memberB,
      };
}
