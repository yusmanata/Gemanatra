import 'package:flutter/foundation.dart';

import '../../core/services/speech_service.dart';
import '../settings/settings_controller.dart';

class SpeechController extends ChangeNotifier {
  SpeechController(this._settings);

  final SettingsController _settings;
  final _service = SpeechService();

  String? _speakingId;
  String? _error;

  String? get speakingId => _speakingId;

  String? get error => _error;

  bool isSpeaking(String id) => _speakingId == id;

  Future<void> toggle(String id, String text, {String language = 'en-US'}) {
    if (_speakingId == id) return stop();
    return speak(id, text, language: language);
  }

  Future<void> speak(
    String id,
    String text, {
    String language = 'en-US',
  }) async {
    _speakingId = id;
    _error = null;
    notifyListeners();

    try {
      await _service.stop();
      // Dibacakan per paragraf karena mesin suara membatasi panjang satu ucapan.
      for (final chunk in _paragraphs(text)) {
        if (_speakingId != id) return;
        await _service.speak(
          chunk,
          language: language,
          rate: _settings.speechRateValue,
        );
      }
    } on Exception {
      _error =
          'Suara tidak dapat diputar. Periksa mesin suara di pengaturan HP.';
    } finally {
      if (_speakingId == id) {
        _speakingId = null;
        notifyListeners();
      }
    }
  }

  Future<void> stop() async {
    _speakingId = null;
    notifyListeners();
    try {
      await _service.stop();
    } on Exception {
      _error =
          'Suara tidak dapat dihentikan. Periksa mesin suara di pengaturan HP.';
    }
  }

  List<String> _paragraphs(String text) => [
    for (final part in text.split('\n'))
      if (part.trim().isNotEmpty) part.trim(),
  ];

  @override
  void dispose() {
    _service.stop();
    super.dispose();
  }
}
