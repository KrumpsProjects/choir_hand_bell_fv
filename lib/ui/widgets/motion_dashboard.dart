import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../services/swing_detector.dart';
import '../../models/swing_direction.dart';
import '../theme.dart';

class MotionDashboard extends StatefulWidget {
  final MotionData? motionData;
  final SwingTriggerEvent? lastTrigger;
  final bool isSensorActive;
  final String statusMessage;
  final String audioLogs;
  final VoidCallback? onEnableWebMotion;

  const MotionDashboard({
    super.key,
    required this.motionData,
    required this.lastTrigger,
    required this.isSensorActive,
    required this.statusMessage,
    required this.audioLogs,
    this.onEnableWebMotion,
  });

  @override
  State<MotionDashboard> createState() => _MotionDashboardState();
}

class _MotionDashboardState extends State<MotionDashboard> {
  bool _showAudioLogs = false;

  @override
  Widget build(BuildContext context) {
    final x = widget.motionData?.x ?? 0.0;
    final y = widget.motionData?.y ?? 0.0;
    final z = widget.motionData?.z ?? 0.0;
    final mag = widget.motionData?.magnitude ?? 0.0;
    final state = widget.motionData?.state ?? DetectorState.idle;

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
          // Web Motion & Audio User Tap Gate Banner (If on Web)
          if (kIsWeb && widget.onEnableWebMotion != null) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: widget.onEnableWebMotion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: HandbellTheme.goldAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.touch_app_rounded, size: 20),
                label: const Text(
                  'ENABLE MOTION & SOUND (TAP HERE)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],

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
                backgroundColor: widget.isSensorActive ? Colors.greenAccent : Colors.orangeAccent,
              ),
              const SizedBox(width: 6),
              Text(
                widget.isSensorActive ? 'Sensors Active' : 'Waiting Permission',
                style: TextStyle(
                  fontSize: 10,
                  color: widget.isSensorActive ? Colors.greenAccent : Colors.orangeAccent,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Live On-Screen Debug Status Readout Line
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black45,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.white10),
            ),
            child: Row(
              children: [
                const Icon(Icons.bug_report_rounded, color: Colors.amberAccent, size: 14),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Debug: ${widget.statusMessage}',
                    style: const TextStyle(
                      fontSize: 10,
                      fontFamily: 'monospace',
                      color: Colors.amberAccent,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (kIsWeb)
                  InkWell(
                    onTap: () {
                      setState(() {
                        _showAudioLogs = !_showAudioLogs;
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        _showAudioLogs ? 'Hide Logs' : 'View Logs',
                        style: const TextStyle(fontSize: 10, color: HandbellTheme.goldAccent, decoration: TextDecoration.underline),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Expandable Audio Diagnostics Log Panel
          if (_showAudioLogs && kIsWeb) ...[
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxHeight: 120),
              padding: const EdgeInsets.all(8),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: HandbellTheme.goldAccent.withValues(alpha: 0.4)),
              ),
              child: SingleChildScrollView(
                child: Text(
                  widget.audioLogs.isEmpty ? 'No audio logs recorded yet.' : widget.audioLogs,
                  style: const TextStyle(
                    fontSize: 9,
                    fontFamily: 'monospace',
                    color: Colors.greenAccent,
                  ),
                ),
              ),
            ),
          ],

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
                widget.lastTrigger != null
                    ? 'Last: ${widget.lastTrigger!.direction.displayName} (${(widget.lastTrigger!.intensity * 100).toInt()}%)'
                    : 'Awaiting swing motion...',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: widget.lastTrigger != null ? widget.lastTrigger!.direction.color : Colors.white38,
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
