import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../../core/services/settings_store.dart';

class SettingsController extends ChangeNotifier {
  final _store = const SettingsStore();

  String _speechRate = 'Normal (1.0x)';
  bool _autoPlay = true;
  bool _highContrast = false;
  String _textSize = 'Normal';

  // rate: laju mesin suara Android (0.5 normal); speed: pengali kecepatan untuk estimasi durasi.
  final Map<String, ({double rate, double speed})> _speechRates = const {
    'Lambat (0.75x)': (rate: 0.35, speed: 0.75),
    'Normal (1.0x)': (rate: 0.5, speed: 1.0),
    'Cepat (1.25x)': (rate: 0.65, speed: 1.25),
  };

  final Map<String, double> _textScales = const {
    'Normal': 1.0,
    'Besar': 1.25,
    'Sangat Besar': 1.5,
  };

  String get speechRate => _speechRate;
  bool get autoPlay => _autoPlay;
  bool get highContrast => _highContrast;
  String get textSize => _textSize;

  double get speechRateValue => _speechRates[_speechRate]?.rate ?? 0.5;
  double get speechSpeed => _speechRates[_speechRate]?.speed ?? 1.0;
  double get textScale => _textScales[_textSize] ?? 1.0;

  UnmodifiableListView<String> get availableSpeechRates =>
      UnmodifiableListView(_speechRates.keys);
  UnmodifiableListView<String> get availableTextSizes =>
      UnmodifiableListView(_textScales.keys);

  Future<void> load() async {
    final saved = await _store.read();
    final rate = saved.speechRate;
    final size = saved.textSize;
    if (rate != null && _speechRates.containsKey(rate)) _speechRate = rate;
    if (size != null && _textScales.containsKey(size)) _textSize = size;
    _autoPlay = saved.autoPlay ?? _autoPlay;
    _highContrast = saved.highContrast ?? _highContrast;
    notifyListeners();
  }

  void setSpeechRate(String rate) {
    if (_speechRate == rate) return;
    _speechRate = rate;
    _changed();
  }

  void toggleAutoPlay(bool value) {
    if (_autoPlay == value) return;
    _autoPlay = value;
    _changed();
  }

  void toggleHighContrast(bool value) {
    if (_highContrast == value) return;
    _highContrast = value;
    _changed();
  }

  void setTextSize(String size) {
    if (_textSize == size) return;
    _textSize = size;
    _changed();
  }

  void _changed() {
    notifyListeners();
    _store.write(
      speechRate: _speechRate,
      autoPlay: _autoPlay,
      highContrast: _highContrast,
      textSize: _textSize,
    );
  }
}
