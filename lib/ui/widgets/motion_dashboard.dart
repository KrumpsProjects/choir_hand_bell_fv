import 'package:material_ui/material_ui.dart';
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

  Color _getStateColor(DetectorState? state) {
    switch (state) {
      case DetectorState.accelerating:
        return Colors.orangeAccent;
      case DetectorState.peakDetected:
        return Colors.amberAccent;
      case DetectorState.braking:
        return HandbellTheme.goldAccent;
      case DetectorState.idle:
      default:
        return Colors.white38;
    }
  }

  @override
  Widget build(BuildContext context) {
    final x = motionData?.x ?? 0.0;
    final y = motionData?.y ?? 0.0;
    final z = motionData?.z ?? 0.0;
    final mag = motionData?.magnitude ?? 0.0;
    final state = motionData?.state ?? DetectorState.idle;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: HandbellTheme.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: HandbellTheme.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.sensors_rounded, color: HandbellTheme.goldAccent, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Motion & Accelerometer Dashboard',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isSensorActive
                      ? Colors.green.withValues(alpha: 0.2)
                      : Colors.orange.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSensorActive ? Colors.green : Colors.orange,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 4,
                      backgroundColor: isSensorActive ? Colors.green : Colors.orange,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isSensorActive ? 'Sensors Active' : 'Touch/Web Mode',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: isSensorActive ? Colors.green : Colors.orange,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Realtime Accelerometer Vector Values
          Row(
            children: [
              _buildAxisGauge('X (Side)', x, HandbellTheme.sideCyan),
              _buildAxisGauge('Y (Vert)', y, Colors.purpleAccent),
              _buildAxisGauge('Z (Fwd/Back)', z, z >= 0 ? HandbellTheme.forwardGreen : HandbellTheme.backwardRed),
              _buildMagnitudeGauge('Magnitude', mag, state),
            ],
          ),
          const SizedBox(height: 12),

          // State and Trigger status
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Detector State',
                      style: TextStyle(fontSize: 10, color: Colors.white54),
                    ),
                    Text(
                      state.name.toUpperCase(),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: _getStateColor(state),
                      ),
                    ),
                  ],
                ),
                const VerticalDivider(color: Colors.white24, width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Last Swing Event',
                        style: TextStyle(fontSize: 10, color: Colors.white54),
                      ),
                      Text(
                        lastTrigger != null
                            ? '${lastTrigger!.direction.displayName} (${(lastTrigger!.intensity * 100).toInt()}% Vol, ${lastTrigger!.peakAccel.toStringAsFixed(1)} m/s²)'
                            : 'No swing detected yet',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: lastTrigger != null
                              ? lastTrigger!.direction.color
                              : Colors.white38,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAxisGauge(String label, double val, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2.0),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.black12,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              val.toStringAsFixed(1),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMagnitudeGauge(String label, double mag, DetectorState state) {
    final color = _getStateColor(state);
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2.0),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.5), width: 1),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              mag.toStringAsFixed(1),
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
