import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String profileEmoji;
  final int profileEmojiColorIndex;
  final String avatarUrl;
  final bool isOnline;
  final DateTime? lastSeen;
  final List<String> pinnedChatIds;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.profileEmoji = '😎',
    this.profileEmojiColorIndex = 1,
    this.avatarUrl = '',
    this.isOnline = false,
    this.lastSeen,
    this.pinnedChatIds = const [],
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return UserModel(
      uid: data['uid'] as String? ?? doc.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      profileEmoji: data['profileEmoji'] as String? ?? '😎',
      profileEmojiColorIndex: data['profileEmojiColorIndex'] as int? ?? 1,
      avatarUrl: data['avatarUrl'] as String? ?? '',
      isOnline: data['isOnline'] as bool? ?? false,
      lastSeen: (data['lastSeen'] as Timestamp?)?.toDate(),
      pinnedChatIds:
          List<String>.from(data['pinnedChatIds'] as List? ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'profileEmoji': profileEmoji,
      'profileEmojiColorIndex': profileEmojiColorIndex,
      'avatarUrl': avatarUrl,
      'isOnline': isOnline,
      'lastSeen': lastSeen != null ? Timestamp.fromDate(lastSeen!) : null,
      'pinnedChatIds': pinnedChatIds,
    };
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? profileEmoji,
    int? profileEmojiColorIndex,
    String? avatarUrl,
    bool? isOnline,
    DateTime? lastSeen,
    List<String>? pinnedChatIds,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      profileEmoji: profileEmoji ?? this.profileEmoji,
      profileEmojiColorIndex:
          profileEmojiColorIndex ?? this.profileEmojiColorIndex,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      pinnedChatIds: pinnedChatIds ?? this.pinnedChatIds,
    );
  }
}
