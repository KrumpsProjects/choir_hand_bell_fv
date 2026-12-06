import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/swing_direction.dart';
import 'motion/motion_event.dart';
import 'motion/motion_service.dart';

enum DetectorState {
  idle,
  accelerating,
  peakDetected,
  braking,
}

class MotionData {
  final double x;
  final double y;
  final double z;
  final double magnitude;
  final DetectorState state;

  const MotionData({
    required this.x,
    required this.y,
    required this.z,
    required this.magnitude,
    required this.state,
  });
}

class SwingTriggerEvent {
  final SwingDirection direction;
  final double intensity; // Scaled 0.2 to 1.0
  final double peakAccel; // Magnitude in m/s^2

  const SwingTriggerEvent({
    required this.direction,
    required this.intensity,
    required this.peakAccel,
  });
}

class SwingDetector {
  double activationThresh;
  double minSwingPeak;
  double hardSwingPeak;
  double stopRatio;

  SwingDetector({
    this.activationThresh = 15.0,
    this.minSwingPeak = 20.0,
    this.hardSwingPeak = 100.0,
    this.stopRatio = 0.70,
  });

  late final MotionService _motionService = getMotionService();
  StreamSubscription<MotionAccelEvent>? _accelSub;

  bool _isSwinging = false;
  double _currentPeakMag = 0.0;
  double _peakX = 0.0;
  double _peakY = 0.0;
  double _peakZ = 0.0;

  DetectorState get state {
    if (!_isSwinging) return DetectorState.idle;
    return DetectorState.accelerating;
  }

  String get sensorStatusMessage => _motionService.statusMessage;

  // Callbacks
  void Function(SwingTriggerEvent event)? onSwingTriggered;
  void Function(MotionData motion)? onMotionUpdated;

  bool _isListening = false;
  bool get isListening => _isListening;

  void startListening() {
    if (_isListening) return;
    _isListening = true;

    try {
      _motionService.start();
      _accelSub = _motionService.accelStream.listen(
        _processAccelerometerEvent,
        onError: (err) {
          debugPrint('SwingDetector sensor error: $err');
        },
      );
    } catch (e) {
      debugPrint('SwingDetector unable to attach accelerometer stream: $e');
    }
  }

  /// Request web motion sensor permissions (specifically for iOS Safari / Android Web)
  Future<bool> requestWebMotionPermission() async {
    final granted = await _motionService.requestPermission();
    if (granted) {
      startListening();
    }
    return granted;
  }

  void stopListening() {
    _accelSub?.cancel();
    _accelSub = null;
    _motionService.stop();
    _isListening = false;
    _resetState();
  }

  void _resetState() {
    _isSwinging = false;
    _currentPeakMag = 0.0;
    _peakX = 0.0;
    _peakY = 0.0;
    _peakZ = 0.0;
  }

  void _processAccelerometerEvent(MotionAccelEvent event) {
    final x = event.x;
    final y = event.y;
    final z = event.z;
    // Calculate 2D horizontal X-Z swing magnitude (ignores vertical Y jitter)
    //final magnitude = sqrt(x * x + y * y + z * z);
    final magnitude = sqrt(x * x + z * z);

    _processSwingLogic(x, y, z, magnitude);

    onMotionUpdated?.call(MotionData(
      x: x,
      y: y,
      z: z,
      magnitude: magnitude,
      state: _isSwinging ? DetectorState.accelerating : DetectorState.idle,
    ));
  }

  void _processSwingLogic(double x, double y, double z, double magnitude) {
    if (!_isSwinging) {
      // START SWING
      if (magnitude > activationThresh) {
        _isSwinging = true;
        _currentPeakMag = magnitude;
        _peakX = x;
        _peakY = y;
        _peakZ = z;
      }
    } else {
      // TRACK SWING
      if (magnitude > _currentPeakMag) {
        // Still accelerating -> update Peak Record
        _currentPeakMag = magnitude;
        _peakX = x;
        _peakY = y;
        _peakZ = z;
      }
      // CHECK FOR BRAKING (Instant Latency Trigger)
      else if (magnitude < (_currentPeakMag * stopRatio)) {
        if (_currentPeakMag > minSwingPeak) {
          // Classify Direction based on recorded Peak values
          final direction = classifySwing(_peakX, _peakY, _peakZ);

          if (direction != null) {
            // Calculate Volume/Intensity (0.2 - 1.0)
            double intensity = (_currentPeakMag - minSwingPeak) / (hardSwingPeak - minSwingPeak);
            intensity = intensity.clamp(0.2, 1.0);

            onSwingTriggered?.call(SwingTriggerEvent(
              direction: direction,
              intensity: intensity,
              peakAccel: _currentPeakMag,
            ));
          }
        }

        // Instant reset so next swing starts accelerating immediately
        _resetState();
      }
    }
  }

  SwingDirection? classifySwing(double x, double y, double z) {
    final absX = x.abs();
    final absY = y.abs();
    final absZ = z.abs();

    // Find the dominant axis
    if (absX > absY && absX > absZ) {
      // X is dominant
      return SwingDirection.side;
    } else if (absZ > absX && absZ > absY) {
      // Z is dominant: check sign
      // Note: On iOS devices (iOS Web/Native), Z-axis accelerometer signs are inverted compared to Android
      final isIOS = defaultTargetPlatform == TargetPlatform.iOS;
      final isForward = isIOS ? (z > 0) : (z < 0);

      if (isForward) {
        return SwingDirection.forward;
      } else {
        return SwingDirection.backward;
      }
    }

    return null;
  }

  /// Triggers a simulated manual swing (useful for web, testing, or UI touch controls)
  void triggerManualSwing(SwingDirection direction, [double intensity = 0.8, double peakAccel = 50.0]) {
    onSwingTriggered?.call(SwingTriggerEvent(
      direction: direction,
      intensity: intensity.clamp(0.1, 1.0),
      peakAccel: peakAccel,
    ));

    _resetState();
    onMotionUpdated?.call(MotionData(
      x: 0,
      y: 0,
      z: 0,
      magnitude: 0,
      state: DetectorState.idle,
    ));
  }

  void dispose() {
    stopListening();
  }
}
