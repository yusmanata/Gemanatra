import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/router.dart';
import 'core/app_scope.dart';
import 'core/theme/app_theme.dart';
import 'features/home/weather_controller.dart';
import 'features/news/news_controller.dart';
import 'features/settings/settings_controller.dart';
import 'features/speech/speech_controller.dart';

void main() => runApp(const GemanatraApp());

class GemanatraApp extends StatefulWidget {
  const GemanatraApp({super.key});

  @override
  State<GemanatraApp> createState() => _GemanatraAppState();
}

class _GemanatraAppState extends State<GemanatraApp> {
  final _news = NewsController();
  final _weather = WeatherController();
  final _settings = SettingsController();
  late final _speech = SpeechController(_settings);

  @override
  void initState() {
    super.initState();
    _news.load();
    _weather.load();
    _settings.load();
  }

  @override
  void dispose() {
    _speech.dispose();
    _settings.dispose();
    _weather.dispose();
    _news.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      news: _news,
      weather: _weather,
      settings: _settings,
      speech: _speech,
      child: ListenableBuilder(
        listenable: _settings,
        builder: (context, _) => GetMaterialApp(
          title: 'Gemanatra',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(highContrast: _settings.highContrast),
          builder: (context, child) {
            final media = MediaQuery.of(context);
            // Skala pengaturan dikalikan skala teks sistem agar keduanya berlaku.
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(
                  media.textScaler.scale(1.0) * _settings.textScale,
                ),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          initialRoute: AppPages.initial,
          getPages: AppPages.routes,
        ),
      ),
    );
  }
}
