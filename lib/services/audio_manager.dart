import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/swing_direction.dart';
import '../models/note_sample.dart';
import 'audio/web_audio_helper.dart';

class AudioManager {
  // Map assigned note to each swing direction
  NoteSample _sideNote = NoteSample.findById('low_c');
  NoteSample _forwardNote = NoteSample.findById('e');
  NoteSample _backwardNote = NoteSample.findById('g');

  NoteSample get sideNote => _sideNote;
  NoteSample get forwardNote => _forwardNote;
  NoteSample get backwardNote => _backwardNote;

  // Pool of AudioPlayers for native overlapping sound triggers
  static const int _poolSize = 8;
  final List<AudioPlayer> _playerPool = [];
  int _nextPlayerIndex = 0;

  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;

    try {
      if (kIsWeb) {
        initWebAudioEngine();
        await _preloadActiveWebNotes();
      } else {
        // Set global low-latency game sonification mode for Android native
        await AudioPlayer.global.setAudioContext(AudioContext(
          android: AudioContextAndroid(
            usageType: AndroidUsageType.game,
            contentType: AndroidContentType.sonification,
            audioFocus: AndroidAudioFocus.gainTransientMayDuck,
          ),
        ));

        // Initialize pool of players for native low-latency concurrent chime playback
        for (int i = 0; i < _poolSize; i++) {
          final player = AudioPlayer();
          await player.setPlayerMode(PlayerMode.lowLatency);
          _playerPool.add(player);
        }
      }

      _isInitialized = true;
      debugPrint('AudioManager initialized.');
    } catch (e) {
      debugPrint('Error initializing AudioManager: $e');
    }
  }

  Future<void> _preloadActiveWebNotes() async {
    if (!kIsWeb) return;
    if (!_sideNote.isNone && _sideNote.assetPath != null) {
      await preloadWebNote(_sideNote.id, _sideNote.assetPath!);
    }
    if (!_forwardNote.isNone && _forwardNote.assetPath != null) {
      await preloadWebNote(_forwardNote.id, _forwardNote.assetPath!);
    }
    if (!_backwardNote.isNone && _backwardNote.assetPath != null) {
      await preloadWebNote(_backwardNote.id, _backwardNote.assetPath!);
    }
  }

  /// Unlocks Web Audio API Context and pre-loads active 3-note buffers into RAM on tap
  Future<void> unlockWebAudio() async {
    if (kIsWeb) {
      initWebAudioEngine();
      await _preloadActiveWebNotes();
      return;
    }

    // Pre-warm native mobile player pool
    for (final player in _playerPool) {
      try {
        await player.setVolume(0.001);
        await player.play(AssetSource('sounds/low_c.mp3'));
        await player.stop();
      } catch (e) {
        debugPrint('Player pool pre-warm exception: $e');
      }
    }
  }

  String getAudioLogs() {
    if (kIsWeb) {
      return getWebAudioLogs();
    }
    return 'Native Audio Engine Active';
  }

  void setNoteForDirection(SwingDirection direction, NoteSample note) {
    switch (direction) {
      case SwingDirection.side:
        _sideNote = note;
        break;
      case SwingDirection.forward:
        _forwardNote = note;
        break;
      case SwingDirection.backward:
        _backwardNote = note;
        break;
    }

    // Preload newly selected note into Web Audio RAM if on Web
    if (kIsWeb && !note.isNone && note.assetPath != null) {
      preloadWebNote(note.id, note.assetPath!);
    }
  }

  NoteSample getNoteForDirection(SwingDirection direction) {
    switch (direction) {
      case SwingDirection.side:
        return _sideNote;
      case SwingDirection.forward:
        return _forwardNote;
      case SwingDirection.backward:
        return _backwardNote;
    }
  }

  Future<void> playNote(NoteSample note, {double volume = 1.0}) async {
    if (note.isNone || note.assetPath == null) return;

    if (kIsWeb) {
      playWebNote(note.id, volume.clamp(0.1, 1.0));
      return;
    }

    try {
      if (_playerPool.isEmpty) {
        final player = AudioPlayer();
        await player.setVolume(volume.clamp(0.0, 1.0));
        await player.play(AssetSource(note.assetPath!));
        return;
      }

      final player = _playerPool[_nextPlayerIndex];
      _nextPlayerIndex = (_nextPlayerIndex + 1) % _playerPool.length;

      await player.stop();
      await player.setVolume(volume.clamp(0.0, 1.0));
      await player.play(AssetSource(note.assetPath!));
    } catch (e) {
      debugPrint('Error playing note ${note.displayName}: $e');
    }
  }

  Future<void> triggerSwingSound(SwingDirection direction, double intensity) async {
    final note = getNoteForDirection(direction);
    await playNote(note, volume: intensity);
  }

  Future<void> testNoteSound(NoteSample note) async {
    await playNote(note, volume: 1.0);
  }

  void dispose() {
    for (final player in _playerPool) {
      player.dispose();
    }
    _playerPool.clear();
  }
}
