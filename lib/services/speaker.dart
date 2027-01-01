import 'package:flutter_tts/flutter_tts.dart';

final FlutterTts _tts = FlutterTts();

/// Reads German text aloud with the device's German voice.
Future<void> speakGerman(String text, {double rate = 0.45}) async {
  await _tts.setLanguage('de-DE');
  await _tts.setSpeechRate(rate);
  await _tts.speak(text);
}

Future<void> stopSpeaking() async {
  await _tts.stop();
}
