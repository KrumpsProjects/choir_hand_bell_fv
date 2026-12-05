import 'package:flutter/material.dart';
import '../../models/swing_direction.dart';
import '../theme.dart';

class TouchSwingPad extends StatelessWidget {
  final Function(SwingDirection direction, double velocity) onSwipeSwing;

  const TouchSwingPad({
    super.key,
    required this.onSwipeSwing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 6.0),
      padding: const EdgeInsets.all(10.0),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12, width: 1),
      ),
      child: Column(
        children: [
          // Swipe Gesture Box
          GestureDetector(
            onPanEnd: (details) {
              final vx = details.velocity.pixelsPerSecond.dx;
              final vy = details.velocity.pixelsPerSecond.dy;
              final speed = details.velocity.pixelsPerSecond.distance;

              if (speed < 150) return; // Ignore slight drags

              final intensity = (speed / 2000.0).clamp(0.4, 1.0);

              if (vx.abs() > vy.abs()) {
                onSwipeSwing(SwingDirection.side, intensity);
              } else {
                if (vy < 0) {
                  onSwipeSwing(SwingDirection.forward, intensity);
                } else {
                  onSwipeSwing(SwingDirection.backward, intensity);
                }
              }
            },
            child: Container(
              height: 70,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    HandbellTheme.goldAccent.withValues(alpha: 0.15),
                    Colors.black26,
                  ],
                  radius: 1.2,
                ),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: HandbellTheme.goldAccent.withValues(alpha: 0.3), width: 1),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.swipe_rounded,
                    size: 24,
                    color: HandbellTheme.goldAccent.withValues(alpha: 0.9),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'SWIPE HERE TO RING BELL',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                      color: HandbellTheme.goldAccent.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Quick Action Trigger Buttons
          Row(
            children: [
              _buildQuickButton(
                context,
                direction: SwingDirection.side,
                label: 'Ring Side',
              ),
              const SizedBox(width: 6),
              _buildQuickButton(
                context,
                direction: SwingDirection.forward,
                label: 'Ring Forward',
              ),
              const SizedBox(width: 6),
              _buildQuickButton(
                context,
                direction: SwingDirection.backward,
                label: 'Ring Backward',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickButton(
    BuildContext context, {
    required SwingDirection direction,
    required String label,
  }) {
    final color = direction.color;
    return Expanded(
      child: ElevatedButton.icon(
        onPressed: () => onSwipeSwing(direction, 0.85),
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withValues(alpha: 0.2),
          foregroundColor: color,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 8),
          side: BorderSide(color: color.withValues(alpha: 0.5), width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        icon: Icon(direction.icon, size: 16),
        label: Text(
          label,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
