import 'package:material_ui/material_ui.dart';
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

  @override
  Widget build(BuildContext context) {
    final dirColor = direction.color;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 12.0),
      decoration: BoxDecoration(
        color: isTriggered ? dirColor.withValues(alpha: 0.25) : HandbellTheme.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isTriggered ? dirColor : HandbellTheme.cardBorder,
          width: isTriggered ? 2.5 : 1.2,
        ),
        boxShadow: [
          if (isTriggered)
            BoxShadow(
              color: dirColor.withValues(alpha: 0.4),
              blurRadius: 12,
              spreadRadius: 2,
            ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Row(
          children: [
            // Direction Icon & Vector Badge
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: dirColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(color: dirColor.withValues(alpha: 0.6), width: 1.5),
              ),
              child: Icon(
                direction.icon,
                color: dirColor,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),

            // Text info & Dropdown Note Picker
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    direction.displayName,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: dirColor,
                    ),
                  ),
                  Text(
                    direction.axisDescription,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Dropdown Note Selector
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black38,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white24, width: 1),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<NoteSample>(
                        value: selectedNote,
                        isExpanded: true,
                        dropdownColor: HandbellTheme.cardSurface,
                        icon: const Icon(Icons.arrow_drop_down, color: HandbellTheme.goldAccent),
                        items: NoteSample.allNotes.map((note) {
                          return DropdownMenuItem<NoteSample>(
                            value: note,
                            child: Row(
                              children: [
                                Text(
                                  note.displayName,
                                  style: TextStyle(
                                    fontWeight: note.isNone ? FontWeight.normal : FontWeight.bold,
                                    color: note.isNone ? Colors.white38 : Colors.white,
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
                                        fontSize: 10,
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
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Test Ring Button
            IconButton.filledTonal(
              onPressed: onTestPressed,
              tooltip: 'Test Ring Sound',
              style: IconButton.styleFrom(
                backgroundColor: dirColor.withValues(alpha: 0.2),
                foregroundColor: dirColor,
              ),
              icon: const Icon(Icons.notifications_active_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
