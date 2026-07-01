import 'package:chat_app/core/theme/app_colors.dart';
import 'package:chat_app/data/models/user_model.dart';
import 'package:chat_app/presentation/widgets/message_bubble.dart';
import 'package:chat_app/presentation/widgets/responsive_body.dart';
import 'package:chat_app/providers/auth_provider.dart';
import 'package:chat_app/providers/chat_provider.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

class ChatDetailScreen extends StatefulWidget {
  const ChatDetailScreen({
    super.key,
    required this.chatId,
    required this.otherUser,
    this.embedded = false,
  });

  final String chatId;
  final UserModel otherUser;
  final bool embedded;

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  ChatProvider? _chatProvider;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initChat());
    _scrollController.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _chatProvider ??= context.read<ChatProvider>();
  }

  void _initChat() {
    final chat = context.read<ChatProvider>();
    final auth = context.read<AuthProvider>();
    chat.watchMessages(widget.chatId);
    final uid = auth.firebaseUser?.uid;
    if (uid != null) {
      chat.markAsRead(chatId: widget.chatId, currentUserId: uid);
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      context.read<ChatProvider>().loadOlderMessages(widget.chatId);
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    _chatProvider?.clearMessages();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text;
    if (text.trim().isEmpty) return;

    final auth = context.read<AuthProvider>();
    final chat = context.read<ChatProvider>();
    final uid = auth.firebaseUser?.uid;
    if (uid == null) return;

    _messageController.clear();
    await chat.sendMessage(
      currentUserId: uid,
      otherUserId: widget.otherUser.uid,
      text: text,
    );
  }

  UserModel _senderFor(String senderId, UserModel? myProfile) {
    if (senderId == myProfile?.uid && myProfile != null) return myProfile;
    if (senderId == widget.otherUser.uid) return widget.otherUser;
    return widget.otherUser;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final chat = context.watch<ChatProvider>();
    final myProfile = auth.currentUserProfile;
    final currentUid = auth.firebaseUser?.uid ?? '';
    final messages = chat.messages;
    final searchQuery = _searchController.text.trim();

    final filteredMessages = searchQuery.isEmpty
        ? messages
        : messages
            .where(
              (m) => m.text.toLowerCase().contains(searchQuery.toLowerCase()),
            )
            .toList();

    final content = Column(
      children: [
        if (widget.embedded)
          _ChatDetailHeader(
            otherUserName: widget.otherUser.name,
            isSearching: _isSearching,
            showBackButton: false,
            onBack: () {},
            onSearchToggle: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) _searchController.clear();
              });
            },
          )
        else
          SafeArea(
            bottom: false,
            child: _ChatDetailHeader(
              otherUserName: widget.otherUser.name,
              isSearching: _isSearching,
              showBackButton: true,
              onBack: () => Navigator.pop(context),
              onSearchToggle: () {
                setState(() {
                  _isSearching = !_isSearching;
                  if (!_isSearching) _searchController.clear();
                });
              },
            ),
          ),
        if (_isSearching)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Rechercher dans la conversation...',
                prefixIcon:
                    Icon(PhosphorIconsRegular.magnifyingGlass, size: 20),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        Expanded(
          child: filteredMessages.isEmpty
              ? Center(
                  child: Text(
                    searchQuery.isEmpty
                        ? 'Envoyez le premier message'
                        : 'Aucun message trouvé',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              : ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  padding: const EdgeInsets.only(bottom: 8),
                  itemCount: filteredMessages.length +
                      (chat.isLoadingMessages ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (chat.isLoadingMessages &&
                        index == filteredMessages.length) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final message = filteredMessages[index];
                    final isMe = message.senderId == currentUid;
                    final sender = _senderFor(message.senderId, myProfile);

                    final showAvatar =
                        index == filteredMessages.length - 1 ||
                            filteredMessages[index + 1].senderId !=
                                message.senderId;

                    return MessageBubble(
                      message: message,
                      isMe: isMe,
                      sender: sender,
                      showAvatar: showAvatar,
                      highlightQuery: searchQuery,
                    );
                  },
                ),
        ),
        _MessageInputBar(
          controller: _messageController,
          onSend: _sendMessage,
        ),
      ],
    );

    if (widget.embedded) {
      return ColoredBox(
        color: AppColors.background,
        child: content,
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ResponsiveBody(child: content),
    );
  }
}

class _ChatDetailHeader extends StatelessWidget {
  const _ChatDetailHeader({
    required this.otherUserName,
    required this.isSearching,
    required this.showBackButton,
    required this.onBack,
    required this.onSearchToggle,
  });

  final String otherUserName;
  final bool isSearching;
  final bool showBackButton;
  final VoidCallback onBack;
  final VoidCallback onSearchToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
      child: Row(
        children: [
          if (showBackButton)
            IconButton(
              onPressed: onBack,
              icon: Icon(PhosphorIconsRegular.caretLeft, size: 24),
            )
          else
            const SizedBox(width: 8),
          Expanded(
            child: Text(
              otherUserName,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            onPressed: onSearchToggle,
            icon: Icon(
              isSearching
                  ? PhosphorIconsRegular.x
                  : PhosphorIconsRegular.magnifyingGlass,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageInputBar extends StatelessWidget {
  const _MessageInputBar({
    required this.controller,
    required this.onSend,
  });

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: const InputDecoration(
                  hintText: 'Type message here',
                ),
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: onSend,
              child: Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  PhosphorIconsFill.paperPlaneRight,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
