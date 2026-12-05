import 'motion_event.dart';

abstract class MotionService {
  Stream<MotionAccelEvent> get accelStream;
  String get statusMessage;

  void start();
  void stop();
  Future<bool> requestPermission();
}

MotionService createMotionService() => throw UnsupportedError('Cannot create MotionService on stub platform.');
