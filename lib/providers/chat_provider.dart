import 'package:chat_app/core/constants/app_constants.dart';
import 'package:chat_app/core/utils/chat_id_utils.dart';
import 'package:chat_app/data/models/chat_model.dart';
import 'package:chat_app/data/models/message_model.dart';
import 'package:chat_app/data/models/user_model.dart';
import 'package:chat_app/data/repositories/auth_repository.dart';
import 'package:chat_app/data/repositories/chat_repository.dart';
import 'package:flutter/foundation.dart';

class ChatProvider extends ChangeNotifier {
  ChatProvider({
    ChatRepository? chatRepository,
    AuthRepository? authRepository,
  })  : _chatRepository = chatRepository ?? ChatRepository(),
        _authRepository = authRepository ?? AuthRepository();

  final ChatRepository _chatRepository;
  final AuthRepository _authRepository;

  List<ChatModel> _chats = [];
  List<UserModel> _users = [];
  List<MessageModel> _messages = [];
  bool _isLoadingMessages = false;
  bool _hasMoreMessages = true;
  String? _errorMessage;

  List<ChatModel> get chats => _chats;
  List<UserModel> get users => _users;
  List<MessageModel> get messages => _messages;
  bool get isLoadingMessages => _isLoadingMessages;
  bool get hasMoreMessages => _hasMoreMessages;
  String? get errorMessage => _errorMessage;

  void watchChats(String userId) {
    _chatRepository.watchUserChats(userId).listen((chats) {
      _chats = chats;
      notifyListeners();
    });
  }

  void watchUsers(String currentUid) {
    _authRepository.watchAllUsersExcept(currentUid).listen((users) {
      _users = users;
      notifyListeners();
    });
  }

  void watchMessages(String chatId) {
    _messages = [];
    _hasMoreMessages = true;
    _chatRepository
        .watchMessages(chatId: chatId)
        .listen((messages) {
      _messages = messages;
      _hasMoreMessages = messages.length >= AppConstants.messagesPageSize;
      notifyListeners();
    });
  }

  Future<void> loadOlderMessages(String chatId) async {
    if (_isLoadingMessages || !_hasMoreMessages || _messages.isEmpty) return;

    final oldest = _messages.last.timestamp;
    if (oldest == null) return;

    _isLoadingMessages = true;
    notifyListeners();

    try {
      final older = await _chatRepository.loadOlderMessages(
        chatId: chatId,
        before: oldest,
      );
      if (older.isEmpty) {
        _hasMoreMessages = false;
      } else {
        _messages = [..._messages, ...older];
        _hasMoreMessages = older.length >= AppConstants.messagesPageSize;
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoadingMessages = false;
      notifyListeners();
    }
  }

  Future<void> sendMessage({
    required String currentUserId,
    required String otherUserId,
    required String text,
  }) async {
    try {
      await _chatRepository.sendMessage(
        currentUserId: currentUserId,
        otherUserId: otherUserId,
        text: text,
      );
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> markAsRead({
    required String chatId,
    required String currentUserId,
  }) {
    return _chatRepository.markMessagesAsRead(
      chatId: chatId,
      currentUserId: currentUserId,
    );
  }

  UserModel? getUserById(String uid) {
    try {
      return _users.firstWhere((u) => u.uid == uid);
    } catch (_) {
      return null;
    }
  }

  String getChatId(String uid1, String uid2) => generateChatId(uid1, uid2);

  void clearMessages() {
    _messages = [];
    _hasMoreMessages = true;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
