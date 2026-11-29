import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../models/voice_language.dart';
import '../models/voice_result.dart';

class VoiceService {
  final stt.SpeechToText _speech = stt.SpeechToText();

  bool _initialized = false;
  bool _initializing = false;
  bool _starting = false;

  List<stt.LocaleName> _availableLocales = [];

  void Function(String)? _onStatus;
  void Function(String)? _onError;

  // =====================================
  // GETTERS
  // =====================================

  bool get isInitialized => _initialized;

  bool get isInitializing => _initializing;

  bool get isListening => _speech.isListening;

  bool get isAvailable => _speech.isAvailable;

  List<stt.LocaleName> get availableLocales {
    return List.unmodifiable(_availableLocales);
  }

  // =====================================
  // INITIALIZE SPEECH RECOGNITION
  // =====================================

  Future<bool> initialize({
    void Function(String)? onStatus,
    void Function(String)? onError,
  }) async {
    _onStatus = onStatus;
    _onError = onError;

    if (_initialized) {
      return true;
    }

    if (_initializing) {
      return false;
    }

    _initializing = true;

    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          _onStatus?.call(status);
        },

        onError: (error) {
          _onError?.call(error.errorMsg);
        },
      );

      if (!available) {
        _onError?.call('Speech recognition is unavailable.');

        return false;
      }

      try {
        _availableLocales = await _speech.locales();
      } catch (_) {
        _availableLocales = [];
      }

      _initialized = true;

      return true;
    } catch (_) {
      _onError?.call('Could not initialize speech recognition.');

      return false;
    } finally {
      _initializing = false;
    }
  }

  // =====================================
  // LOCALE NORMALIZATION
  // =====================================

  String normalizeLocale(String locale) {
    return locale.replaceAll('_', '-').toLowerCase();
  }

  // =====================================
  // LANGUAGE RESOLUTION
  // =====================================

  String? resolveLocale(VoiceLanguage language) {
    final preferred = normalizeLocale(language.localeId);

    // Try the exact preferred locale.

    for (final locale in _availableLocales) {
      if (normalizeLocale(locale.localeId) == preferred) {
        return locale.localeId;
      }
    }

    // Try another locale of the same language.

    for (final locale in _availableLocales) {
      final normalized = normalizeLocale(locale.localeId);

      if (normalized == language.languageCode ||
          normalized.startsWith('${language.languageCode}-')) {
        return locale.localeId;
      }
    }

    return null;
  }

  bool supportsLanguage(VoiceLanguage language) {
    return resolveLocale(language) != null;
  }

  List<VoiceLanguage> get supportedLanguages {
    return VoiceLanguage.values.where(supportsLanguage).toList();
  }

  // =====================================
  // START LISTENING
  // =====================================

  Future<void> startListening({
    required VoiceLanguage language,

    required void Function(VoiceResult) onResult,

    void Function(double)? onSoundLevel,
  }) async {
    if (!_initialized) {
      throw StateError('Speech recognition is not initialized.');
    }

    if (_starting || _speech.isListening) {
      throw StateError('Speech recognition is already active.');
    }

    final resolvedLocale = resolveLocale(language);

    if (resolvedLocale == null && _availableLocales.isNotEmpty) {
      throw StateError(
        '${language.nativeName} is not available '
        'on this device.',
      );
    }

    final localeId = resolvedLocale ?? language.localeId;

    _starting = true;

    try {
      await _speech.listen(
        // UPDATED SPEECH RECOGNITION API

        listenOptions: stt.SpeechListenOptions(
          localeId: localeId,

          listenFor: const Duration(seconds: 30),

          pauseFor: const Duration(seconds: 4),

          partialResults: true,

          cancelOnError: true,

          listenMode: stt.ListenMode.dictation,
        ),

        // MICROPHONE SOUND LEVEL
        onSoundLevelChange: (level) {
          onSoundLevel?.call(level);
        },

        // SPEECH RECOGNITION RESULT
        onResult: (result) {
          final confidence = result.confidence;

          final validConfidence =
              result.hasConfidenceRating &&
              confidence.isFinite &&
              confidence >= 0 &&
              confidence <= 1;

          final voiceResult = VoiceResult(
            transcript: result.recognizedWords,

            language: language,

            confidence: validConfidence ? confidence : null,

            isFinal: result.finalResult,

            timestamp: DateTime.now(),
          );

          onResult(voiceResult);
        },
      );
    } finally {
      _starting = false;
    }
  }

  // =====================================
  // STOP LISTENING
  // =====================================

  Future<void> stopListening() async {
    if (!_initialized) return;

    await _speech.stop();
  }

  // =====================================
  // CANCEL LISTENING
  // =====================================

  Future<void> cancelListening() async {
    if (!_initialized) return;

    await _speech.cancel();
  }

  // =====================================
  // USER-FRIENDLY ERROR MESSAGES
  // =====================================

  String friendlyError(String error) {
    switch (error) {
      case 'error_no_match':
        return 'No speech was recognized. '
            'Please try again.';

      case 'error_speech_timeout':
        return 'No speech was detected. '
            'Tap the microphone and try again.';

      case 'error_permission':
      case 'error_permission_denied':
      case 'not-allowed':
        return 'Microphone permission is required.';

      case 'error_network':
      case 'error_network_timeout':
      case 'network':
        return 'Speech recognition encountered '
            'a network problem.';

      case 'error_audio':
      case 'audio-capture':
        return 'Could not access the microphone.';

      case 'error_busy':
        return 'Speech recognition is busy. '
            'Please try again.';

      case 'error_language_not_supported':
      case 'error_language_unavailable':
      case 'language-not-supported':
        return 'The selected language is unavailable '
            'on this device.';

      default:
        return 'Speech recognition encountered '
            'a problem. Please try again.';
    }
  }
}
