import 'package:material_ui/material_ui.dart';
import '../../models/swing_direction.dart';
import '../theme.dart';

class PhoneDiagramWidget extends StatelessWidget {
  final SwingDirection? activeDirection;

  const PhoneDiagramWidget({
    super.key,
    this.activeDirection,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: HandbellTheme.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: HandbellTheme.cardBorder, width: 1.2),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.phone_android_rounded, color: HandbellTheme.goldAccent, size: 20),
              const SizedBox(width: 8),
              Text(
                'Handbell Swing Directions',
                style: HandbellTheme.scriptSubheaderStyle.copyWith(fontSize: 22),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Directional Diagram Image with Glow Stack
          Stack(
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/phone_directions.png',
                  height: 220,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 180,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.open_in_full_rounded, color: HandbellTheme.goldAccent, size: 40),
                          SizedBox(height: 8),
                          Text('Side (X) • Forward (Z+) • Back (Z-)', style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Dynamic glow overlay when active
              if (activeDirection != null)
                Positioned.fill(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: activeDirection!.color,
                        width: 3.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: activeDirection!.color.withValues(alpha: 0.5),
                          blurRadius: 20,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),

          Text(
            'Swing phone firmly and stop suddenly (braking) to ring the assigned bell chime.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontStyle: FontStyle.italic,
              color: Colors.white.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
