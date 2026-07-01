import 'package:chat_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

enum AppNavTab { messages, calls, profile }

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
  });

  final AppNavTab currentTab;
  final ValueChanged<AppNavTab> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(32, 8, 32, 20),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            icon: PhosphorIconsFill.chatTeardropDots,
            inactiveIcon: PhosphorIconsRegular.chatTeardropDots,
            isActive: currentTab == AppNavTab.messages,
            onTap: () => onTabSelected(AppNavTab.messages),
          ),
          _NavItem(
            icon: PhosphorIconsRegular.phone,
            inactiveIcon: PhosphorIconsRegular.phone,
            isActive: currentTab == AppNavTab.calls,
            onTap: () => onTabSelected(AppNavTab.calls),
          ),
          _NavItem(
            icon: PhosphorIconsFill.user,
            inactiveIcon: PhosphorIconsRegular.user,
            isActive: currentTab == AppNavTab.profile,
            onTap: () => onTabSelected(AppNavTab.profile),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.inactiveIcon,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final IconData inactiveIcon;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isActive ? icon : inactiveIcon,
            size: 26,
            color: isActive ? AppColors.primary : AppColors.textSecondary,
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: isActive ? 6 : 0,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}
