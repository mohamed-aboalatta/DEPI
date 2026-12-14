import 'package:flutter/widgets.dart';

/// Responsive layout breakpoints.
abstract final class Breakpoints {
  static const double compact = 600;
  static const double medium = 1024;
  static const double expanded = 1024;

  static bool isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < compact;
}

/// Convenient screen-size access for widgets.
extension ScreenSizeExtension on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);
}
