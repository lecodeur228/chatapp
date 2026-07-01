import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

abstract final class ResponsiveLayout {
  static const desktopBreakpoint = 900.0;
  static const webMaxWidth = 1280.0;
  static const sidebarWidth = 380.0;

  static bool isDesktop(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= desktopBreakpoint;
  }

  static bool get isWeb => kIsWeb;
}
