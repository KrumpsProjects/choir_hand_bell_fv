import 'package:material_ui/material_ui.dart';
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
      margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: HandbellTheme.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: HandbellTheme.cardBorder, width: 1.2),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12.0, left: 14.0, right: 14.0),
            child: Row(
              children: [
                const Icon(Icons.touch_app_rounded, color: HandbellTheme.goldAccent, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Touch & Swipe Bell Simulation Pad',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                Text(
                  'Swipe or Tap to Ring',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Swipe Gesture Box
          GestureDetector(
            onPanEnd: (details) {
              final vx = details.velocity.pixelsPerSecond.dx;
              final vy = details.velocity.pixelsPerSecond.dy;
              final speed = details.velocity.pixelsPerSecond.distance;

              if (speed < 150) return; // Ignore slight drags

              // Scale velocity to intensity 0.4 .. 1.0
              final intensity = (speed / 2000.0).clamp(0.4, 1.0);

              if (vx.abs() > vy.abs()) {
                // Horizontal Swipe -> Side Swing
                onSwipeSwing(SwingDirection.side, intensity);
              } else {
                if (vy < 0) {
                  // Swipe Up -> Forward Swing
                  onSwipeSwing(SwingDirection.forward, intensity);
                } else {
                  // Swipe Down -> Backward Swing
                  onSwipeSwing(SwingDirection.backward, intensity);
                }
              }
            },
            child: Container(
              height: 110,
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 12.0),
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    HandbellTheme.goldAccent.withValues(alpha: 0.12),
                    Colors.black38,
                  ],
                  radius: 1.2,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: HandbellTheme.goldAccent.withValues(alpha: 0.3), width: 1),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.swipe_rounded,
                        size: 36,
                        color: HandbellTheme.goldAccent.withValues(alpha: 0.8),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'SWIPE HERE TO RING BELL',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: HandbellTheme.goldAccent.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Swipe ↔ Side  |  Swipe ↑ Forward  |  Swipe ↓ Backward',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Quick Action Trigger Buttons
          Padding(
            padding: const EdgeInsets.only(left: 12.0, right: 12.0, bottom: 12.0),
            child: Row(
              children: [
                _buildQuickButton(
                  context,
                  direction: SwingDirection.side,
                  label: 'Ring Side',
                ),
                const SizedBox(width: 8),
                _buildQuickButton(
                  context,
                  direction: SwingDirection.forward,
                  label: 'Ring Forward',
                ),
                const SizedBox(width: 8),
                _buildQuickButton(
                  context,
                  direction: SwingDirection.backward,
                  label: 'Ring Backward',
                ),
              ],
            ),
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
          backgroundColor: color.withValues(alpha: 0.18),
          foregroundColor: color,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 10),
          side: BorderSide(color: color.withValues(alpha: 0.6), width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        icon: Icon(direction.icon, size: 18),
        label: Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
