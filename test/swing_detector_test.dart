import 'package:flutter_test/flutter_test.dart';
import 'package:choir_hand_bell/models/swing_direction.dart';
import 'package:choir_hand_bell/models/note_sample.dart';
import 'package:choir_hand_bell/services/swing_detector.dart';

void main() {
  group('NoteSample Tests', () {
    test('allNotes contains 14 options including None', () {
      expect(NoteSample.allNotes.length, 14);
      expect(NoteSample.allNotes.first.id, 'none');
      expect(NoteSample.allNotes.first.isNone, true);
    });

    test('findById returns correct NoteSample', () {
      final lowC = NoteSample.findById('low_c');
      expect(lowC.displayName, 'C Low');
      expect(lowC.pitchName, 'C4');
      expect(lowC.assetPath, 'sounds/low_c.mp3');

      final unknown = NoteSample.findById('unknown_sample');
      expect(unknown, NoteSample.none);
    });
  });

  group('SwingDirection Tests', () {
    test('SwingDirection metadata extensions return valid labels', () {
      expect(SwingDirection.side.displayName, 'Side Swing');
      expect(SwingDirection.forward.displayName, 'Forward Swing');
      expect(SwingDirection.backward.displayName, 'Backward Swing');

      expect(SwingDirection.side.axisDescription.contains('X-Axis'), true);
      expect(SwingDirection.forward.axisDescription.contains('Z+ Axis'), true);
      expect(SwingDirection.backward.axisDescription.contains('Z- Axis'), true);
    });
  });

  group('SwingDetector Classification & Logic Tests', () {
    late SwingDetector detector;

    setUp(() {
      detector = SwingDetector(
        activationThresh: 15.0,
        minSwingPeak: 20.0,
        hardSwingPeak: 100.0,
        stopRatio: 0.70,
      );
    });

    tearDown(() {
      detector.dispose();
    });

    test('classifySwing correctly identifies dominant X, Z- (Forward), Z+ (Backward)', () {
      // X dominant
      expect(detector.classifySwing(30.0, 5.0, 10.0), SwingDirection.side);

      // Z dominant negative -> Forward
      expect(detector.classifySwing(5.0, 5.0, -30.0), SwingDirection.forward);

      // Z dominant positive -> Backward
      expect(detector.classifySwing(5.0, 5.0, 30.0), SwingDirection.backward);

      // Y dominant -> null (unknown)
      expect(detector.classifySwing(5.0, 30.0, 5.0), null);
    });

    test('triggerManualSwing emits correct direction and scaled intensity', () async {
      SwingTriggerEvent? lastEvent;
      detector.onSwingTriggered = (event) {
        lastEvent = event;
      };

      detector.triggerManualSwing(SwingDirection.side, 0.8, 50.0);

      expect(lastEvent, isNotNull);
      expect(lastEvent!.direction, SwingDirection.side);
      expect(lastEvent!.intensity, 0.8);
      expect(lastEvent!.peakAccel, 50.0);
    });
  });
}
