import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';
import 'motion_event.dart';
import 'motion_service_stub.dart';

class MobileMotionService implements MotionService {
  StreamSubscription<UserAccelerometerEvent>? _sub;
  final _controller = StreamController<MotionAccelEvent>.broadcast();

  String _status = 'Native Mobile Accelerometer Active';

  @override
  Stream<MotionAccelEvent> get accelStream => _controller.stream;

  @override
  String get statusMessage => _status;

  @override
  void start() {
    _sub?.cancel();
    try {
      _sub = userAccelerometerEventStream(
        samplingPeriod: SensorInterval.gameInterval,
      ).listen((event) {
        _controller.add(MotionAccelEvent(event.x, event.y, event.z));
      }, onError: (err) {
        _status = 'Sensor Error: $err';
      });
      _status = 'Listening (Mobile 50Hz)';
    } catch (e) {
      _status = 'Sensor Error: $e';
    }
  }

  @override
  void stop() {
    _sub?.cancel();
    _sub = null;
    _status = 'Stopped';
  }

  @override
  Future<bool> requestPermission() async {
    return true; // Native mobile platforms do not require browser motion permissions
  }
}

MotionService createMotionService() => MobileMotionService();
