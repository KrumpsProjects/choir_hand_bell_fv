import 'dart:async';
import 'dart:js_interop';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

@JS('window.webAudioEngine.initCtxOnUserGesture')
external void _initCtxOnUserGesture();

@JS('window.webAudioEngine.loadBufferBytes')
external void _loadWebBufferBytes(JSString key, JSUint8Array bytes, JSString assetPath);

@JS('window.webAudioEngine.play')
external void _playWebBuffer(JSString key, JSNumber volume);

@JS('window.webAudioEngine.getLogs')
external JSString? _getWebAudioLogs();

void initWebAudioEngine() {
  try {
    _initCtxOnUserGesture();
  } catch (_) {}
}

Future<void> preloadWebNote(String key, String assetPath) async {
  try {
    final ByteData data = await rootBundle.load('assets/$assetPath');
    final Uint8List bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    _loadWebBufferBytes(key.toJS, bytes.toJS, assetPath.toJS);
  } catch (e) {
    debugPrint('preloadWebNote error for $key ($assetPath): $e');
  }
}

void playWebNote(String key, double volume) {
  try {
    _playWebBuffer(key.toJS, volume.toJS);
  } catch (_) {}
}

String getWebAudioLogs() {
  try {
    final logsJS = _getWebAudioLogs();
    if (logsJS != null) {
      return logsJS.toDart;
    }
  } catch (_) {}
  return 'No Web Audio logs available';
}
