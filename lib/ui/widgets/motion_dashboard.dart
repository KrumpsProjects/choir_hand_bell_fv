import 'package:flutter/material.dart';
import '../../services/swing_detector.dart';
import '../../models/swing_direction.dart';
import '../theme.dart';

class MotionDashboard extends StatelessWidget {
  final MotionData? motionData;
  final SwingTriggerEvent? lastTrigger;
  final bool isSensorActive;

  const MotionDashboard({
    super.key,
    required this.motionData,
    required this.lastTrigger,
    required this.isSensorActive,
  });

  @override
  Widget build(BuildContext context) {
    final x = motionData?.x ?? 0.0;
    final y = motionData?.y ?? 0.0;
    final z = motionData?.z ?? 0.0;
    final mag = motionData?.magnitude ?? 0.0;
    final state = motionData?.state ?? DetectorState.idle;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 6.0),
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12, width: 1),
      ),
      child: Column(
        children: [
          // Header Row
          Row(
            children: [
              const Icon(Icons.sensors_rounded, color: HandbellTheme.goldAccent, size: 16),
              const SizedBox(width: 6),
              const Text(
                'Motion Dashboard',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
              const Spacer(),
              CircleAvatar(
                radius: 4,
                backgroundColor: isSensorActive ? Colors.greenAccent : Colors.orangeAccent,
              ),
              const SizedBox(width: 6),
              Text(
                isSensorActive ? 'Sensors Active' : 'Web / Touch Mode',
                style: TextStyle(
                  fontSize: 10,
                  color: isSensorActive ? Colors.greenAccent : Colors.orangeAccent,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Compact Vectors Row
          Row(
            children: [
              _buildCompactBadge('X', x, HandbellTheme.sideCyan),
              _buildCompactBadge('Y', y, Colors.purpleAccent),
              _buildCompactBadge('Z', z, z >= 0 ? HandbellTheme.backwardRed : HandbellTheme.forwardGreen),
              _buildCompactBadge('Mag', mag, HandbellTheme.goldAccent),
            ],
          ),
          const SizedBox(height: 6),

          // Last Event Summary Strip
          Row(
            children: [
              Text(
                'State: ${state.name.toUpperCase()}',
                style: const TextStyle(fontSize: 10, color: Colors.white54, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Text(
                lastTrigger != null
                    ? 'Last: ${lastTrigger!.direction.displayName} (${(lastTrigger!.intensity * 100).toInt()}%)'
                    : 'Awaiting swing motion...',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: lastTrigger != null ? lastTrigger!.direction.color : Colors.white38,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompactBadge(String label, double val, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2.0),
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 9, color: color, fontWeight: FontWeight.bold),
            ),
            Text(
              val.toStringAsFixed(1),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
