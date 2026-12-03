import 'package:material_ui/material_ui.dart';

enum SwingDirection {
  side,
  forward,
  backward,
}

extension SwingDirectionExtension on SwingDirection {
  String get displayName {
    switch (this) {
      case SwingDirection.side:
        return 'Side Swing';
      case SwingDirection.forward:
        return 'Forward Swing';
      case SwingDirection.backward:
        return 'Backward Swing';
    }
  }

  String get axisDescription {
    switch (this) {
      case SwingDirection.side:
        return 'Side-to-Side (X-Axis)';
      case SwingDirection.forward:
        return 'Screen / Forward (Z+ Axis)';
      case SwingDirection.backward:
        return 'Back / Reverse (Z- Axis)';
    }
  }

  IconData get icon {
    switch (this) {
      case SwingDirection.side:
        return Icons.swap_horiz_rounded;
      case SwingDirection.forward:
        return Icons.arrow_upward_rounded;
      case SwingDirection.backward:
        return Icons.arrow_downward_rounded;
    }
  }

  Color get color {
    switch (this) {
      case SwingDirection.side:
        return const Color(0xFF00E5FF); // Cyan
      case SwingDirection.forward:
        return const Color(0xFF4CAF50); // Green
      case SwingDirection.backward:
        return const Color(0xFFFF5252); // Red Accent
    }
  }
}
