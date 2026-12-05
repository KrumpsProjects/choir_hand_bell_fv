import 'package:flutter/material.dart';
import '../../models/swing_direction.dart';
import '../../models/note_sample.dart';
import '../theme.dart';

class DirectionCard extends StatelessWidget {
  final SwingDirection direction;
  final NoteSample selectedNote;
  final ValueChanged<NoteSample?> onNoteChanged;
  final VoidCallback onTestPressed;
  final bool isTriggered;

  const DirectionCard({
    super.key,
    required this.direction,
    required this.selectedNote,
    required this.onNoteChanged,
    required this.onTestPressed,
    this.isTriggered = false,
  });

  String get _directionScriptTitle {
    switch (direction) {
      case SwingDirection.side:
        return 'Side Swing (Side-to-Side)';
      case SwingDirection.forward:
        return 'Forward Swing (Screen)';
      case SwingDirection.backward:
        return 'Backward Swing (Back)';
    }
  }

  @override
  Widget build(BuildContext context) {
    final dirColor = direction.color;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Script Title Above Dropdown
          Text(
            _directionScriptTitle,
            style: HandbellTheme.scriptSectionStyle,
          ),
          const SizedBox(height: 6),

          // Dropdown Container
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: isTriggered ? dirColor.withValues(alpha: 0.25) : HandbellTheme.cardSurfaceBlue,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isTriggered ? dirColor : HandbellTheme.cardBorderBlue,
                width: isTriggered ? 2.5 : 1.2,
              ),
              boxShadow: [
                if (isTriggered)
                  BoxShadow(
                    color: dirColor.withValues(alpha: 0.5),
                    blurRadius: 14,
                    spreadRadius: 2,
                  ),
              ],
            ),
            child: Row(
              children: [
                // Direction indicator dot
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: dirColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: dirColor.withValues(alpha: 0.6),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // Note Dropdown Picker
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<NoteSample>(
                      value: selectedNote,
                      isExpanded: true,
                      dropdownColor: HandbellTheme.cardSurfaceBlue,
                      icon: const Icon(Icons.arrow_drop_down, color: Colors.white70),
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                      items: NoteSample.allNotes.map((note) {
                        return DropdownMenuItem<NoteSample>(
                          value: note,
                          child: Row(
                            children: [
                              Text(
                                note.displayName,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: note.isNone ? FontWeight.normal : FontWeight.bold,
                                  color: note.isNone ? Colors.white54 : Colors.white,
                                ),
                              ),
                              const Spacer(),
                              if (!note.isNone)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: HandbellTheme.goldAccent.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    note.pitchName,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: HandbellTheme.goldAccent,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: onNoteChanged,
                    ),
                  ),
                ),

                // Quick Test Sound Ring Icon
                IconButton(
                  onPressed: onTestPressed,
                  tooltip: 'Test Ring Sound',
                  icon: Icon(
                    Icons.notifications_active_rounded,
                    color: isTriggered ? dirColor : HandbellTheme.goldAccent,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
