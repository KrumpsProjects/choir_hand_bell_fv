import 'dart:js_interop';

@JS('window.unlockIosAudio')
external void _unlockIosAudio();

void unlockIosWebAudio() {
  try {
    _unlockIosAudio();
  } catch (_) {}
}
