import 'package:flutter/material.dart';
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
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: HandbellTheme.parchmentBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: HandbellTheme.parchmentBorder, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Image.asset(
                'assets/images/phone_directions.png',
                height: 220,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 180,
                    alignment: Alignment.center,
                    color: HandbellTheme.parchmentBackground,
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.phone_android_rounded, color: Colors.black87, size: 48),
                        SizedBox(height: 8),
                        Text(
                          'Front • Back • Side',
                          style: TextStyle(
                            fontFamily: 'EuphoriaScript',
                            fontSize: 22,
                            color: Colors.black87,
                          ),
                        ),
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
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: activeDirection!.color,
                      width: 4.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: activeDirection!.color.withValues(alpha: 0.6),
                        blurRadius: 20,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
