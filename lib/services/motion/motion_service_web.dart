import 'dart:async';
import 'dart:js_interop';
import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;
import 'motion_event.dart';
import 'motion_service_stub.dart';

@JS('window.requestIosMotionPermission')
external JSPromise<JSString>? _requestIosMotionPermission();

class WebMotionService implements MotionService {
  final _controller = StreamController<MotionAccelEvent>.broadcast();
  JSFunction? _jsEventListener;

  String _status = 'Waiting for user tap to enable motion...';

  @override
  Stream<MotionAccelEvent> get accelStream => _controller.stream;

  @override
  String get statusMessage => _status;

  @override
  Future<bool> requestPermission() async {
    try {
      _status = 'Requesting Web Motion Permission...';

      final promise = _requestIosMotionPermission();
      if (promise != null) {
        final resultJS = await promise.toDart;
        final result = resultJS.toDart;
        if (result == 'granted') {
          _status = 'Permission Granted. Starting Web Sensors...';
          start();
          return true;
        } else {
          _status = 'Permission Denied ($result)';
          return false;
        }
      }

      _status = 'Permission Granted (Standard Web). Starting...';
      start();
      return true;
    } catch (e) {
      debugPrint('Web motion permission request exception: $e');
      _status = 'Starting Web Sensors... ($e)';
      start();
      return true;
    }
  }

  @override
  void start() {
    stop();

    try {
      _jsEventListener = ((web.Event event) {
        final motionEvent = event as web.DeviceMotionEvent;
        double? x, y, z;

        // Primary: linear acceleration (without gravity)
        final accel = motionEvent.acceleration;
        if (accel != null && (accel.x != null || accel.y != null || accel.z != null)) {
          x = accel.x;
          y = accel.y;
          z = accel.z;
        }

        // Fallback: acceleration Including Gravity if linear accel is unpopulated
        if (x == null || y == null || z == null) {
          final accelGrav = motionEvent.accelerationIncludingGravity;
          if (accelGrav != null) {
            x = accelGrav.x;
            y = accelGrav.y;
            z = accelGrav.z;
          }
        }

        if (x != null && y != null && z != null) {
          _status = 'Listening (Web devicemotion)';
          _controller.add(MotionAccelEvent(x, y, z));
        }
      }).toJS;

      web.window.addEventListener('devicemotion', _jsEventListener);
      _status = 'Listening to devicemotion events';
    } catch (e) {
      _status = 'Error attaching devicemotion listener: $e';
      debugPrint(_status);
    }
  }

  @override
  void stop() {
    if (_jsEventListener != null) {
      web.window.removeEventListener('devicemotion', _jsEventListener);
      _jsEventListener = null;
    }
    _status = 'Stopped';
  }
}

MotionService createMotionService() => WebMotionService();
