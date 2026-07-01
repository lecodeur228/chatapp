import 'package:chat_app/core/theme/app_colors.dart';
import 'package:chat_app/core/utils/responsive_layout.dart';
import 'package:flutter/material.dart';

class ResponsiveBody extends StatelessWidget {
  const ResponsiveBody({
    super.key,
    required this.child,
    this.maxWidth = AppSpacing.maxContentWidth,
    this.padding = EdgeInsets.zero,
    this.expandOnWeb = false,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsets padding;
  final bool expandOnWeb;

  @override
  Widget build(BuildContext context) {
    final effectiveMaxWidth = expandOnWeb && ResponsiveLayout.isWeb
        ? ResponsiveLayout.webMaxWidth
        : maxWidth;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: effectiveMaxWidth),
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
