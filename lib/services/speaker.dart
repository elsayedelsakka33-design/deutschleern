import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';

final AudioPlayer _player = AudioPlayer();
final FlutterTts _tts = FlutterTts();

/// Plays German audio. Uses the phone's own German voice when one is
/// installed (usually the most natural). Otherwise plays the bundled file.
Future<void> playAudio(String? asset, String fallbackText) async {
  final available = await _tts.isLanguageAvailable('de-DE');
  if (available == true || available == 1) {
    await speakGerman(fallbackText);
    return;
  }
  if (asset != null) {
    try {
      await _player.stop();
      await _player.play(AssetSource(asset));
      return;
    } catch (_) {
      // Missing file or playback failure: speak with the device voice.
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
