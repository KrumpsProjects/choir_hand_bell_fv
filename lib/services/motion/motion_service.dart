import 'motion_service_stub.dart';
import 'motion_service_mobile.dart' if (dart.library.js_interop) 'motion_service_web.dart' as impl;

export 'motion_service_stub.dart';

MotionService getMotionService() => impl.createMotionService();
