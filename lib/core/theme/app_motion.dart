import 'package:flutter/widgets.dart';

/// Motion tokens: 200–350 ms with `easeOutCubic`.
abstract final class AppMotion {
  static const short = Duration(milliseconds: 200);
  static const medium = Duration(milliseconds: 280);
  static const long = Duration(milliseconds: 350);
  static const curve = Curves.easeOutCubic;

  /// Returns [duration], or [Duration.zero] when the user asked the system
  /// to reduce motion.
  static Duration of(BuildContext context, Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }
}
