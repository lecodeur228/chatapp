import 'package:chat_app/core/theme/app_colors.dart';
import 'package:chat_app/core/utils/date_utils.dart';
import 'package:chat_app/data/models/message_model.dart';
import 'package:chat_app/data/models/user_model.dart';
import 'package:chat_app/presentation/widgets/emoji_avatar.dart';
import 'package:flutter/material.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    required this.sender,
    required this.showAvatar,
    this.highlightQuery = '',
  });

  final MessageModel message;
  final bool isMe;
  final UserModel sender;
  final bool showAvatar;
  final String highlightQuery;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            if (showAvatar)
              EmojiAvatar(
                emoji: sender.profileEmoji,
                backgroundColor: EmojiAvatar.colorFromIndex(
                  sender.profileEmojiColorIndex,
                ),
                size: 36,
                fontSize: 18,
              )
            else
              const SizedBox(width: 36),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (isMe) ...[
                  Padding(
                    padding: const EdgeInsets.only(right: 8, bottom: 4),
                    child: Text(
                      formatMessageTime(message.timestamp),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                          ),
                    ),
                  ),
                ],
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isMe
                          ? AppColors.bubbleOutgoing
                          : AppColors.bubbleIncoming,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(20),
                        topRight: const Radius.circular(20),
                        bottomLeft: Radius.circular(isMe ? 20 : 6),
                        bottomRight: Radius.circular(isMe ? 6 : 20),
                      ),
                    ),
                    child: _MessageText(
                      text: message.text,
                      isMe: isMe,
                      highlightQuery: highlightQuery,
                    ),
                  ),
                ),
                if (!isMe) ...[
                  Padding(
                    padding: const EdgeInsets.only(left: 8, bottom: 4),
                    child: Text(
                      formatMessageTime(message.timestamp),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                          ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (isMe) ...[
            const SizedBox(width: 8),
            if (showAvatar)
              EmojiAvatar(
                emoji: sender.profileEmoji,
                backgroundColor: EmojiAvatar.colorFromIndex(
                  sender.profileEmojiColorIndex,
                ),
                size: 36,
                fontSize: 18,
              )
            else
              const SizedBox(width: 36),
          ],
        ],
      ),
    );
  }
}

class _MessageText extends StatelessWidget {
  const _MessageText({
    required this.text,
    required this.isMe,
    required this.highlightQuery,
  });

  final String text;
  final bool isMe;
  final String highlightQuery;

  @override
  Widget build(BuildContext context) {
    final baseStyle = TextStyle(
      color: isMe ? Colors.white : AppColors.textPrimary,
      fontSize: 14,
      height: 1.4,
    );

    if (highlightQuery.isEmpty) {
      return Text(text, style: baseStyle);
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = highlightQuery.toLowerCase();
    if (!lowerText.contains(lowerQuery)) {
      return Text(text, style: baseStyle);
    }

    final spans = <TextSpan>[];
    var start = 0;
    var index = lowerText.indexOf(lowerQuery);
    while (index != -1) {
      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index), style: baseStyle));
      }
      spans.add(
        TextSpan(
          text: text.substring(index, index + highlightQuery.length),
          style: baseStyle.copyWith(
            backgroundColor: Colors.yellow.withValues(alpha: 0.5),
            fontWeight: FontWeight.w700,
          ),
        ),
      );
      start = index + highlightQuery.length;
      index = lowerText.indexOf(lowerQuery, start);
    }
    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start), style: baseStyle));
    }

    return RichText(text: TextSpan(children: spans));
  }
}
