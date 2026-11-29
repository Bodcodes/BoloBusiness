import 'package:shared_preferences/shared_preferences.dart';

import '../models/voice_language.dart';

class VoicePreferencesService {
  static const String languageKey = 'preferred_voice_language';

  Future<void> saveLanguage(VoiceLanguage language) async {
    final prefs = await SharedPreferences.getInstance();

    final saved = await prefs.setString(languageKey, language.languageCode);

    if (!saved) {
      throw StateError('Could not save language preference.');
    }
  }

  Future<VoiceLanguage> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();

    final savedLanguage = prefs.getString(languageKey);

    for (final language in VoiceLanguage.values) {
      if (language.languageCode == savedLanguage) {
        return language;
      }
    }

    return VoiceLanguage.english;
  }
}
