class NoteSample {
  final String id;
  final String displayName;
  final String? assetPath;
  final String pitchName;

  const NoteSample({
    required this.id,
    required this.displayName,
    required this.assetPath,
    required this.pitchName,
  });

  bool get isNone => assetPath == null || id == 'none';

  static const NoteSample none = NoteSample(
    id: 'none',
    displayName: 'None (Muted)',
    assetPath: null,
    pitchName: 'Mute',
  );

  static const List<NoteSample> allNotes = [
    none,
    // Octave 4
    NoteSample(id: 'c4', displayName: 'C4', assetPath: 'sounds/c4.mp3', pitchName: 'C4'),
    NoteSample(id: 'd4', displayName: 'D4', assetPath: 'sounds/d4.mp3', pitchName: 'D4'),
    NoteSample(id: 'e4', displayName: 'E4', assetPath: 'sounds/e4.mp3', pitchName: 'E4'),
    NoteSample(id: 'f4', displayName: 'F4', assetPath: 'sounds/f4.mp3', pitchName: 'F4'),
    NoteSample(id: 'g4', displayName: 'G4', assetPath: 'sounds/g4.mp3', pitchName: 'G4'),
    NoteSample(id: 'a4', displayName: 'A4', assetPath: 'sounds/a4.mp3', pitchName: 'A4'),
    NoteSample(id: 'b4', displayName: 'B4', assetPath: 'sounds/b4.mp3', pitchName: 'B4'),
    // Octave 5
    NoteSample(id: 'c5', displayName: 'C5', assetPath: 'sounds/c5.mp3', pitchName: 'C5'),
    NoteSample(id: 'd5', displayName: 'D5', assetPath: 'sounds/d5.mp3', pitchName: 'D5'),
    NoteSample(id: 'e5', displayName: 'E5', assetPath: 'sounds/e5.mp3', pitchName: 'E5'),
    NoteSample(id: 'f5', displayName: 'F5', assetPath: 'sounds/f5.mp3', pitchName: 'F5'),
    NoteSample(id: 'g5', displayName: 'G5', assetPath: 'sounds/g5.mp3', pitchName: 'G5'),
    NoteSample(id: 'a5', displayName: 'A5', assetPath: 'sounds/a5.mp3', pitchName: 'A5'),
    NoteSample(id: 'b5', displayName: 'B5', assetPath: 'sounds/b5.mp3', pitchName: 'B5'),
    // Octave 6
    NoteSample(id: 'c6', displayName: 'C6', assetPath: 'sounds/c6.mp3', pitchName: 'C6'),
    NoteSample(id: 'd6', displayName: 'D6', assetPath: 'sounds/d6.mp3', pitchName: 'D6'),
    NoteSample(id: 'e6', displayName: 'E6', assetPath: 'sounds/e6.mp3', pitchName: 'E6'),
    NoteSample(id: 'f6', displayName: 'F6', assetPath: 'sounds/f6.mp3', pitchName: 'F6'),
    NoteSample(id: 'g6', displayName: 'G6', assetPath: 'sounds/g6.mp3', pitchName: 'G6'),
    NoteSample(id: 'a6', displayName: 'A6', assetPath: 'sounds/a6.mp3', pitchName: 'A6'),
    NoteSample(id: 'b6', displayName: 'B6', assetPath: 'sounds/b6.mp3', pitchName: 'B6'),
    // Octave 7
    NoteSample(id: 'c7', displayName: 'C7', assetPath: 'sounds/c7.mp3', pitchName: 'C7'),
  ];

  static NoteSample findById(String id) {
    return allNotes.firstWhere(
      (n) => n.id == id,
      orElse: () => none,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NoteSample && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
