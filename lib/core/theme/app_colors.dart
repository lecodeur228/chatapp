import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFF4A6CF7);
  static const primaryLight = Color(0xFF6B85FF);
  static const background = Color(0xFFF8F9FC);
  static const surface = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF1A1D26);
  static const textSecondary = Color(0xFF8E95A9);
  static const textHint = Color(0xFFB4BAC7);
  static const divider = Color(0xFFEDF0F5);
  static const bubbleIncoming = Color(0xFFF3F4F8);
  static const bubbleOutgoing = Color(0xFF4A6CF7);
  static const unreadDot = Color(0xFF4A6CF7);
  static const inputFill = Color(0xFFF3F4F8);

  static const emojiBackgrounds = [
    Color(0xFFFFE8EC),
    Color(0xFFFFF3D6),
    Color(0xFFE8F4FF),
    Color(0xFFE8F8EF),
    Color(0xFFF0E8FF),
    Color(0xFFE8EEF5),
    Color(0xFFFFEDE0),
    Color(0xFFE0F7FA),
  ];
}

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const maxContentWidth = 480.0;
  static const webAuthMaxWidth = 420.0;
}

abstract final class AppRadius {
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const bubble = 20.0;
}
