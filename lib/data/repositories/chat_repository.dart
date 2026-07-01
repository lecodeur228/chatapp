import 'package:chat_app/core/constants/app_constants.dart';
import 'package:chat_app/core/constants/firestore_constants.dart';
import 'package:chat_app/core/utils/chat_id_utils.dart';
import 'package:chat_app/data/models/chat_model.dart';
import 'package:chat_app/data/models/message_model.dart';
import 'package:chat_app/data/services/firebase_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatRepository {
  final FirebaseFirestore _firestore = FirebaseService.firestore;

  Stream<List<ChatModel>> watchUserChats(String userId) {
    return _firestore
        .collection(FirestoreConstants.chatsCollection)
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageTimestamp', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map(ChatModel.fromFirestore).toList());
  }

  Stream<List<MessageModel>> watchMessages({
    required String chatId,
    int limit = AppConstants.messagesPageSize,
  }) {
    return _firestore
        .collection(FirestoreConstants.chatsCollection)
        .doc(chatId)
        .collection(FirestoreConstants.messagesSubcollection)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map(MessageModel.fromFirestore).toList());
  }

  Future<List<MessageModel>> loadOlderMessages({
    required String chatId,
    required DateTime before,
    int limit = AppConstants.messagesPageSize,
  }) async {
    final snapshot = await _firestore
        .collection(FirestoreConstants.chatsCollection)
        .doc(chatId)
        .collection(FirestoreConstants.messagesSubcollection)
        .orderBy('timestamp', descending: true)
        .startAfter([Timestamp.fromDate(before)])
        .limit(limit)
        .get();

    return snapshot.docs.map(MessageModel.fromFirestore).toList();
  }

  Future<void> sendMessage({
    required String currentUserId,
    required String otherUserId,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final chatId = generateChatId(currentUserId, otherUserId);
    final chatRef =
        _firestore.collection(FirestoreConstants.chatsCollection).doc(chatId);

    final chatDoc = await chatRef.get();
    if (!chatDoc.exists) {
      await chatRef.set({
        'participants': [currentUserId, otherUserId],
        'lastMessage': trimmed,
        'lastMessageSenderId': currentUserId,
        'unreadBy': [otherUserId],
        'lastMessageTimestamp': FieldValue.serverTimestamp(),
      });
    } else {
      await chatRef.update({
        'lastMessage': trimmed,
        'lastMessageSenderId': currentUserId,
        'unreadBy': [otherUserId],
        'lastMessageTimestamp': FieldValue.serverTimestamp(),
      });
    }

    final message = MessageModel(
      id: '',
      senderId: currentUserId,
      text: trimmed,
    );

    await chatRef
        .collection(FirestoreConstants.messagesSubcollection)
        .add(message.toFirestore());
  }

  Future<void> markMessagesAsRead({
    required String chatId,
    required String currentUserId,
  }) async {
    final chatRef =
        _firestore.collection(FirestoreConstants.chatsCollection).doc(chatId);

    await chatRef.update({
      'unreadBy': FieldValue.arrayRemove([currentUserId]),
    });

    final unread = await chatRef
        .collection(FirestoreConstants.messagesSubcollection)
        .where('senderId', isNotEqualTo: currentUserId)
        .where('isRead', isEqualTo: false)
        .get();

    if (unread.docs.isEmpty) return;

    final batch = _firestore.batch();
    for (final doc in unread.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }
}
