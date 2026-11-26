import 'package:flutter_tts/flutter_tts.dart';

class SpeechService {
  final _tts = FlutterTts();

  // Selesai saat ucapan habis atau dihentikan lewat stop().
  Future<void> speak(
    String text, {
    required String language,
    required double rate,
  }) async {
    await _tts.awaitSpeakCompletion(true);
    await _tts.setLanguage(language);
    await _tts.setSpeechRate(rate);
    await _tts.speak(text);
  }

  Future<void> stop() => _tts.stop();
}
