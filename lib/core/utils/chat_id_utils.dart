/// Génère un identifiant unique pour une conversation 1-to-1.
String generateChatId(String uid1, String uid2) {
  final ids = [uid1, uid2]..sort();
  return '${ids[0]}_${ids[1]}';
}

String getOtherParticipantId(List<String> participants, String currentUid) {
  return participants.firstWhere((id) => id != currentUid);
}
