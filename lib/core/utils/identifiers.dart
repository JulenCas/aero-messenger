String normalizeUsername(String value) => value.trim().toLowerCase();
bool isValidUsername(String value) =>
    RegExp(r'^[A-Za-z0-9_.]{3,24}$').hasMatch(value);
String directChatId(String firstUid, String secondUid) {
  final ids = [firstUid, secondUid]..sort();
  return '${ids[0]}_${ids[1]}';
}
