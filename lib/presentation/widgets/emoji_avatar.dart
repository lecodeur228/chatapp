import 'package:chat_app/core/constants/profile_emojis.dart';
import 'package:chat_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class EmojiAvatar extends StatelessWidget {
  const EmojiAvatar({
    super.key,
    required this.emoji,
    this.backgroundColor,
    this.size = 52,
    this.fontSize,
    this.onTap,
  });

  final String emoji;
  final Color? backgroundColor;
  final double size;
  final double? fontSize;
  final VoidCallback? onTap;

  static Color colorFromIndex(int index) {
    return AppColors.emojiBackgrounds[
        index.abs() % AppColors.emojiBackgrounds.length];
  }

  static Color colorFromUid(String uid) {
    return colorFromIndex(uid.hashCode);
  }

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.emojiBackgrounds.first;
    final resolvedEmoji =
        emoji.isNotEmpty ? emoji : ProfileEmojis.defaultEmoji;
    final emojiSize = fontSize ?? size * 0.46;

    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        resolvedEmoji,
        style: TextStyle(fontSize: emojiSize),
      ),
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: avatar);
    }
    return avatar;
  }
}

class EmojiPickerGrid extends StatelessWidget {
  const EmojiPickerGrid({
    super.key,
    required this.selectedEmoji,
    required this.selectedColorIndex,
    required this.onEmojiSelected,
    required this.onColorSelected,
  });

  final String selectedEmoji;
  final int selectedColorIndex;
  final ValueChanged<String> onEmojiSelected;
  final ValueChanged<int> onColorSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: EmojiAvatar(
            emoji: selectedEmoji,
            backgroundColor: EmojiAvatar.colorFromIndex(selectedColorIndex),
            size: 88,
            fontSize: 42,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Couleur de fond',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: List.generate(AppColors.emojiBackgrounds.length, (index) {
            final color = AppColors.emojiBackgrounds[index];
            final isSelected = index == selectedColorIndex;
            return GestureDetector(
              onTap: () => onColorSelected(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : Colors.transparent,
                    width: 2.5,
                  ),
                ),
                child: isSelected
                    ? const Icon(Icons.check, size: 16, color: AppColors.primary)
                    : null,
              ),
            );
          }),
        ),
        const SizedBox(height: 24),
        Text(
          'Choisir un emoji',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 6,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemCount: ProfileEmojis.emojis.length,
          itemBuilder: (context, index) {
            final emoji = ProfileEmojis.emojis[index];
            final isSelected = emoji == selectedEmoji;
            return GestureDetector(
              onTap: () => onEmojiSelected(emoji),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withValues(alpha: 0.12)
                      : AppColors.inputFill,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : Colors.transparent,
                    width: 2,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(emoji, style: const TextStyle(fontSize: 26)),
              ),
            );
          },
        ),
      ],
    );
  }
}
