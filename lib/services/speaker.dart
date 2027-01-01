import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';

final AudioPlayer _player = AudioPlayer();
final FlutterTts _tts = FlutterTts();

/// Plays a bundled audio file (assets/audio/...). Falls back to the device
/// German voice if the file is missing.
Future<void> playAudio(String? asset, String fallbackText) async {
  if (asset != null) {
    try {
      await _player.stop();
      await _player.play(AssetSource(asset));
      return;
    } catch (_) {
      // File missing or playback failed: use the device voice below.
    }
  }
  await speakGerman(fallbackText);
}

/// Reads German text aloud with the device's German voice.
Future<void> speakGerman(String text, {double rate = 0.45}) async {
  await _tts.setLanguage('de-DE');
  await _tts.setSpeechRate(rate);
  await _tts.speak(text);
}

Future<void> stopSpeaking() async {
  await _player.stop();
  await _tts.stop();
}
