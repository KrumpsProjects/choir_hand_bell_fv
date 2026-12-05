import 'web_audio_stub.dart' if (dart.library.js_interop) 'web_audio_web.dart' as impl;

void initWebAudioEngine() => impl.initWebAudioEngine();
Future<void> preloadWebNote(String key, String assetPath) => impl.preloadWebNote(key, assetPath);
void playWebNote(String key, double volume) => impl.playWebNote(key, volume);
String getWebAudioLogs() => impl.getWebAudioLogs();
