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
    NoteSample(
      id: 'low_c',
      displayName: 'C Low',
      assetPath: 'sounds/low_c.mp3',
      pitchName: 'C4',
    ),
    NoteSample(
      id: 'cdb',
      displayName: 'C♯ / D♭',
      assetPath: 'sounds/cdb.mp3',
      pitchName: 'C#4',
    ),
    NoteSample(
      id: 'd',
      displayName: 'D',
      assetPath: 'sounds/d.mp3',
      pitchName: 'D4',
    ),
    NoteSample(
      id: 'deb',
      displayName: 'D♯ / E♭',
      assetPath: 'sounds/deb.mp3',
      pitchName: 'D#4',
    ),
    NoteSample(
      id: 'e',
      displayName: 'E',
      assetPath: 'sounds/e.mp3',
      pitchName: 'E4',
    ),
    NoteSample(
      id: 'f',
      displayName: 'F',
      assetPath: 'sounds/f.mp3',
      pitchName: 'F4',
    ),
    NoteSample(
      id: 'fgb',
      displayName: 'F♯ / G♭',
      assetPath: 'sounds/fgb.mp3',
      pitchName: 'F#4',
    ),
    NoteSample(
      id: 'g',
      displayName: 'G',
      assetPath: 'sounds/g.mp3',
      pitchName: 'G4',
    ),
    NoteSample(
      id: 'gab',
      displayName: 'G♯ / A♭',
      assetPath: 'sounds/gab.mp3',
      pitchName: 'G#4',
    ),
    NoteSample(
      id: 'a',
      displayName: 'A',
      assetPath: 'sounds/a.mp3',
      pitchName: 'A4',
    ),
    NoteSample(
      id: 'abb',
      displayName: 'A♯ / B♭',
      assetPath: 'sounds/abb.mp3',
      pitchName: 'A#4',
    ),
    NoteSample(
      id: 'b',
      displayName: 'B',
      assetPath: 'sounds/b.mp3',
      pitchName: 'B4',
    ),
    NoteSample(
      id: 'high_c',
      displayName: 'C High',
      assetPath: 'sounds/high_c.mp3',
      pitchName: 'C5',
    ),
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
