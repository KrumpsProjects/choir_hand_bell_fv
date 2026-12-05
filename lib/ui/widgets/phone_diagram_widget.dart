import 'package:flutter/material.dart';
import '../theme.dart';

class PhoneDiagramWidget extends StatelessWidget {
  const PhoneDiagramWidget({super.key});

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
        child: Padding(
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
      ),
    );
  }
}
