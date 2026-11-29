import 'package:flutter_test/flutter_test.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:bolobusiness/models/voice_language.dart';

import 'package:bolobusiness/services/voice_preferences_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late VoicePreferencesService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({});

    service = VoicePreferencesService();
  });

  group('Voice language preferences', () {
    test('Default language is English', () async {
      final language = await service.loadLanguage();

      expect(language, VoiceLanguage.english);
    });

    test('Bengali preference is saved', () async {
      await service.saveLanguage(VoiceLanguage.bengali);

      expect(await service.loadLanguage(), VoiceLanguage.bengali);
    });

    test('Hindi preference is saved', () async {
      await service.saveLanguage(VoiceLanguage.hindi);

      expect(await service.loadLanguage(), VoiceLanguage.hindi);
    });

    test('Language preference can change', () async {
      await service.saveLanguage(VoiceLanguage.bengali);

      await service.saveLanguage(VoiceLanguage.english);

      expect(await service.loadLanguage(), VoiceLanguage.english);
    });

    test('Preference survives service recreation', () async {
      await service.saveLanguage(VoiceLanguage.hindi);

      final newService = VoicePreferencesService();

      expect(await newService.loadLanguage(), VoiceLanguage.hindi);
    });

    test('Invalid saved language uses English', () async {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        VoicePreferencesService.languageKey,
        'invalid_language',
      );

      expect(await service.loadLanguage(), VoiceLanguage.english);
    });
  });
}
