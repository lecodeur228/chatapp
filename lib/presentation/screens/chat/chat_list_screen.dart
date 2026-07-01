import 'package:chat_app/core/constants/app_constants.dart';
import 'package:chat_app/core/theme/app_colors.dart';
import 'package:chat_app/core/utils/chat_id_utils.dart';
import 'package:chat_app/core/utils/responsive_layout.dart';
import 'package:chat_app/data/models/chat_model.dart';
import 'package:chat_app/data/models/user_model.dart';
import 'package:chat_app/presentation/screens/auth/login_screen.dart';
import 'package:chat_app/presentation/screens/chat/chat_detail_screen.dart';
import 'package:chat_app/presentation/widgets/app_bottom_nav_bar.dart';
import 'package:chat_app/presentation/widgets/chat_tile.dart';
import 'package:chat_app/presentation/widgets/emoji_avatar.dart';
import 'package:chat_app/presentation/widgets/responsive_body.dart';
import 'package:chat_app/providers/auth_provider.dart';
import 'package:chat_app/providers/chat_provider.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  AppNavTab _currentTab = AppNavTab.messages;
  bool _isSearching = false;
  final _searchController = TextEditingController();
  UserModel? _selectedUser;
  String? _selectedChatId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initData());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _initData() {
    final auth = context.read<AuthProvider>();
    final chat = context.read<ChatProvider>();
    final uid = auth.firebaseUser?.uid;
    if (uid == null) return;
    chat.watchChats(uid);
    chat.watchUsers(uid);
  }

  void _openChat(UserModel user) {
    final auth = context.read<AuthProvider>();
    final chat = context.read<ChatProvider>();
    final currentUid = auth.firebaseUser!.uid;
    final chatId = chat.getChatId(currentUid, user.uid);

    if (ResponsiveLayout.isDesktop(context)) {
      setState(() {
        _selectedUser = user;
        _selectedChatId = chatId;
      });
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatDetailScreen(chatId: chatId, otherUser: user),
      ),
    );
  }

  UserModel? _resolveOtherUser(ChatModel chatItem, String currentUid) {
    final otherId = getOtherParticipantId(chatItem.participants, currentUid);
    return context.read<ChatProvider>().getUserById(otherId);
  }

  List<_ChatListEntry> _buildChatEntries({
    required List<ChatModel> chats,
    required String currentUid,
    required List<String> pinnedIds,
    required String query,
  }) {
    final entries = <_ChatListEntry>[];

    for (final chatItem in chats) {
      final user = _resolveOtherUser(chatItem, currentUid);
      if (user == null) continue;

      final matchesQuery = query.isEmpty ||
          user.name.toLowerCase().contains(query) ||
          chatItem.lastMessage.toLowerCase().contains(query);

      if (!matchesQuery) continue;

      entries.add(
        _ChatListEntry(
          chat: chatItem,
          user: user,
          isPinned: pinnedIds.contains(chatItem.id),
        ),
      );
    }

    entries.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      final aTime = a.chat.lastMessageTimestamp;
      final bTime = b.chat.lastMessageTimestamp;
      if (aTime == null && bTime == null) return 0;
      if (aTime == null) return 1;
      if (bTime == null) return -1;
      return bTime.compareTo(aTime);
    });

    return entries;
  }

  Future<void> _signOut() async {
    await context.read<AuthProvider>().signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _showNewChatSheet() {
    final chat = context.read<ChatProvider>();
    final query = _searchController.text.trim().toLowerCase();
    final users = query.isEmpty
        ? chat.users
        : chat.users
            .where((u) => u.name.toLowerCase().contains(query))
            .toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Nouvelle conversation',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Expanded(
                  child: users.isEmpty
                      ? const Center(child: Text('Aucun contact trouvé'))
                      : ListView.separated(
                          controller: scrollController,
                          itemCount: users.length,
                          separatorBuilder: (_, index) =>
                              const Divider(height: 1, indent: 72),
                          itemBuilder: (context, index) {
                            final user = users[index];
                            return ContactTile(
                              user: user,
                              onTap: () {
                                Navigator.pop(context);
                                _openChat(user);
                              },
                            );
                          },
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (ResponsiveLayout.isDesktop(context)) {
      return _buildDesktopLayout(context);
    }
    return _buildMobileLayout(context);
  }

  Widget _buildDesktopLayout(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profile = auth.currentUserProfile;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: ResponsiveLayout.webMaxWidth,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.divider),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.88,
                child: Row(
                  children: [
                    SizedBox(
                      width: ResponsiveLayout.sidebarWidth,
                      child: _buildSidebar(context, showBottomNav: false),
                    ),
                    const VerticalDivider(width: 1, color: AppColors.divider),
                    Expanded(
                      child: _selectedUser != null && _selectedChatId != null
                          ? ChatDetailScreen(
                              key: ValueKey(_selectedChatId),
                              chatId: _selectedChatId!,
                              otherUser: _selectedUser!,
                              embedded: true,
                            )
                          : _DesktopEmptyChat(profile: profile),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showNewChatSheet,
        child: Icon(PhosphorIconsBold.pencilSimple),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ResponsiveBody(
        child: SafeArea(
          child: _buildSidebar(context, showBottomNav: true),
        ),
      ),
      floatingActionButton: _currentTab == AppNavTab.messages
          ? Padding(
              padding: const EdgeInsets.only(bottom: 72),
              child: FloatingActionButton(
                onPressed: _showNewChatSheet,
                child: Icon(PhosphorIconsBold.pencilSimple),
              ),
            )
          : null,
    );
  }

  Widget _buildSidebar(BuildContext context, {required bool showBottomNav}) {
    final auth = context.watch<AuthProvider>();
    final chat = context.watch<ChatProvider>();
    final profile = auth.currentUserProfile;
    final currentUid = auth.firebaseUser?.uid ?? '';
    final pinnedIds = profile?.pinnedChatIds ?? [];
    final query = _searchController.text.trim().toLowerCase();

    final entries = _buildChatEntries(
      chats: chat.chats,
      currentUid: currentUid,
      pinnedIds: pinnedIds,
      query: query,
    );

    final pinned = entries.where((e) => e.isPinned).toList();
    final recent = entries.where((e) => !e.isPinned).toList();

    return Column(
      children: [
        _MessagesHeader(
          profile: profile,
          isSearching: _isSearching,
          searchController: _searchController,
          onProfileTap: showBottomNav
              ? null
              : () => _showProfileDialog(context, profile),
          onSearchToggle: () {
            setState(() {
              _isSearching = !_isSearching;
              if (!_isSearching) _searchController.clear();
            });
          },
          onSearchChanged: (_) => setState(() {}),
        ),
        if (_currentTab == AppNavTab.messages || !showBottomNav)
          Expanded(
            child: entries.isEmpty
                ? Center(
                    child: Text(
                      query.isEmpty
                          ? 'Aucune conversation.\nAppuyez sur + pour discuter.'
                          : 'Aucun résultat pour "$query"',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  )
                : ListView(
                    children: [
                      if (pinned.isNotEmpty) ...[
                        const SectionHeader(title: 'Pinned chat'),
                        ...pinned.map(
                          (e) => ChatTile(
                            user: e.user,
                            lastMessage: e.chat.lastMessage,
                            lastMessageTime: e.chat.lastMessageTimestamp,
                            hasUnread: e.chat.hasUnreadFor(currentUid),
                            isSelected: _selectedUser?.uid == e.user.uid,
                            onTap: () => _openChat(e.user),
                            onLongPress: () => auth.togglePinChat(
                              e.chat.id,
                              pin: false,
                            ),
                          ),
                        ),
                      ],
                      if (recent.isNotEmpty) ...[
                        const SectionHeader(title: 'Recent chat'),
                        ...recent.map(
                          (e) => ChatTile(
                            user: e.user,
                            lastMessage: e.chat.lastMessage,
                            lastMessageTime: e.chat.lastMessageTimestamp,
                            hasUnread: e.chat.hasUnreadFor(currentUid),
                            isSelected: _selectedUser?.uid == e.user.uid,
                            onTap: () => _openChat(e.user),
                            onLongPress: () => auth.togglePinChat(
                              e.chat.id,
                              pin: true,
                            ),
                          ),
                        ),
                      ],
                      if (showBottomNav) const SizedBox(height: 80),
                    ],
                  ),
          )
        else if (_currentTab == AppNavTab.profile)
          Expanded(child: _ProfileView(profile: profile, onSignOut: _signOut))
        else
          const Expanded(child: _CallsPlaceholder()),
        if (showBottomNav)
          AppBottomNavBar(
            currentTab: _currentTab,
            onTabSelected: (tab) {
              if (tab == AppNavTab.calls) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Les appels ne sont pas disponibles.'),
                  ),
                );
                return;
              }
              setState(() => _currentTab = tab);
            },
          ),
      ],
    );
  }

  void _showProfileDialog(BuildContext context, UserModel? profile) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(profile?.name ?? 'Profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (profile != null)
              EmojiAvatar(
                emoji: profile.profileEmoji,
                backgroundColor:
                    EmojiAvatar.colorFromIndex(profile.profileEmojiColorIndex),
                size: 72,
              ),
            const SizedBox(height: 12),
            Text(profile?.email ?? ''),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _signOut();
            },
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );
  }
}

class _ChatListEntry {
  const _ChatListEntry({
    required this.chat,
    required this.user,
    required this.isPinned,
  });

  final ChatModel chat;
  final UserModel user;
  final bool isPinned;
}

class _MessagesHeader extends StatelessWidget {
  const _MessagesHeader({
    required this.profile,
    required this.isSearching,
    required this.searchController,
    required this.onSearchToggle,
    required this.onSearchChanged,
    this.onProfileTap,
  });

  final UserModel? profile;
  final bool isSearching;
  final TextEditingController searchController;
  final VoidCallback onSearchToggle;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback? onProfileTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              if (profile != null)
                EmojiAvatar(
                  emoji: profile!.profileEmoji,
                  backgroundColor: EmojiAvatar.colorFromIndex(
                    profile!.profileEmojiColorIndex,
                  ),
                  size: 44,
                  onTap: onProfileTap,
                )
              else
                const SizedBox(width: 44),
              Expanded(
                child: Text(
                  AppConstants.appName,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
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
          if (isSearching) ...[
            const SizedBox(height: 8),
            TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Rechercher une conversation...',
                prefixIcon: Icon(PhosphorIconsRegular.magnifyingGlass, size: 20),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView({
    required this.profile,
    required this.onSignOut,
  });

  final UserModel? profile;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    if (profile == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 40),
          EmojiAvatar(
            emoji: profile!.profileEmoji,
            backgroundColor:
                EmojiAvatar.colorFromIndex(profile!.profileEmojiColorIndex),
            size: 96,
            fontSize: 48,
          ),
          const SizedBox(height: 16),
          Text(profile!.name, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(profile!.email, style: Theme.of(context).textTheme.bodyMedium),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onSignOut,
              icon: Icon(PhosphorIconsRegular.signOut),
              label: const Text('Se déconnecter'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CallsPlaceholder extends StatelessWidget {
  const _CallsPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            PhosphorIconsRegular.phone,
            size: 48,
            color: AppColors.textHint,
          ),
          const SizedBox(height: 16),
          Text(
            'Appels non disponibles',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
        ],
      ),
    );
  }
}

class _DesktopEmptyChat extends StatelessWidget {
  const _DesktopEmptyChat({required this.profile});

  final UserModel? profile;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              PhosphorIconsFill.chatTeardropDots,
              size: 64,
              color: AppColors.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Sélectionnez une conversation',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            if (profile != null) ...[
              const SizedBox(height: 8),
              Text(
                'Connecté en tant que ${profile!.name}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
