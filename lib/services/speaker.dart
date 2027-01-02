import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';

final AudioPlayer _player = AudioPlayer();
final FlutterTts _tts = FlutterTts();

/// Plays the bundled natural-voice file first (assets/audio/...).
/// If the file is missing, falls back to the phone's German voice.
Future<void> playAudio(String? asset, String fallbackText) async {
  if (asset != null) {
    try {
      await _player.stop();
      await _player.play(AssetSource(asset));
      return;
    } catch (_) {
      // Missing file or playback failure: use the phone voice below.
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
