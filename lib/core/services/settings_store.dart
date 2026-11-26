import 'package:shared_preferences/shared_preferences.dart';

typedef SavedSettings = ({
  String? speechRate,
  bool? autoPlay,
  bool? highContrast,
  String? textSize,
});

class SettingsStore {
  const SettingsStore();

  Future<SavedSettings> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return (
        speechRate: prefs.getString('speech_rate'),
        autoPlay: prefs.getBool('auto_play'),
        highContrast: prefs.getBool('high_contrast'),
        textSize: prefs.getString('text_size'),
      );
    } on Exception {
      // Gagal membaca berarti pengaturan bawaan dipakai.
      return (
        speechRate: null,
        autoPlay: null,
        highContrast: null,
        textSize: null,
      );
    }
  }

  Future<void> write({
    required String speechRate,
    required bool autoPlay,
    required bool highContrast,
    required String textSize,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('speech_rate', speechRate);
      await prefs.setBool('auto_play', autoPlay);
      await prefs.setBool('high_contrast', highContrast);
      await prefs.setString('text_size', textSize);
    } on Exception {
      // Gagal menyimpan hanya berarti pengaturan tidak bertahan setelah aplikasi ditutup.
    }
  }
}
