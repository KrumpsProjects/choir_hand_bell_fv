import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;
import 'motion_event.dart';
import 'motion_service_stub.dart';

@JS('DeviceMotionEvent.requestPermission')
external JSPromise<JSString>? _requestDeviceMotionPermission();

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

      // Check if iOS Safari DeviceMotionEvent.requestPermission exists
      if (_hasDeviceMotionPermissionFunction()) {
        final promise = _requestDeviceMotionPermission();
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
      }

      // Standard Android Chrome or browsers without explicit requestPermission function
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

  bool _hasDeviceMotionPermissionFunction() {
    try {
      final windowObj = web.window as JSObject;
      if (windowObj.hasProperty('DeviceMotionEvent'.toJS).toDart) {
        final deviceMotionEvent = windowObj.getProperty('DeviceMotionEvent'.toJS) as JSObject?;
        if (deviceMotionEvent != null) {
          return deviceMotionEvent.hasProperty('requestPermission'.toJS).toDart;
        }
      }
    } catch (_) {}
    return false;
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
        if (accel != null) {
          x = accel.x;
          y = accel.y;
          z = accel.z;
        }

        // Fallback: acceleration Including Gravity if linear accel is unpopulated
        if ((x == null || y == null || z == null) || (x == 0 && y == 0 && z == 0)) {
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
