import 'dart:js_interop';

@JS('window.webAudioEngine.init')
external void _initWebAudio();

@JS('window.webAudioEngine.loadBuffer')
external void _loadWebBuffer(JSString key, JSString url);

@JS('window.webAudioEngine.play')
external void _playWebBuffer(JSString key, JSNumber volume);

void initWebAudioEngine() {
  try {
    _initWebAudio();
  } catch (_) {}
}

void preloadWebNote(String key, String assetPath) {
  try {
    final url = 'assets/$assetPath';
    _loadWebBuffer(key.toJS, url.toJS);
  } catch (_) {}
}

void playWebNote(String key, double volume) {
  try {
    _playWebBuffer(key.toJS, volume.toJS);
  } catch (_) {}
}
