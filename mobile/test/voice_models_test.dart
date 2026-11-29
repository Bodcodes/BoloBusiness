import 'package:flutter_test/flutter_test.dart';

import 'package:bolobusiness/models/voice_language.dart';
import 'package:bolobusiness/models/voice_result.dart';
import 'package:bolobusiness/models/voice_state.dart';

void main() {
  group('Voice language models', () {
    test('Bengali uses Indian locale', () {
      expect(VoiceLanguage.bengali.localeId, 'bn-IN');
    });

    test('Hindi uses Indian locale', () {
      expect(VoiceLanguage.hindi.localeId, 'hi-IN');
    });

    test('English uses Indian locale', () {
      expect(VoiceLanguage.english.localeId, 'en-IN');
    });
  });

  group('Voice state tests', () {
    test('Listening is a busy state', () {
      expect(VoiceState.listening.isBusy, isTrue);
    });

    test('Processing is a busy state', () {
      expect(VoiceState.processing.isBusy, isTrue);
    });

    test('Completed is not a busy state', () {
      expect(VoiceState.completed.isBusy, isFalse);
    });
  });

  group('Voice result tests', () {
    test('Transcript is detected correctly', () {
      final result = VoiceResult(
        transcript: 'Sales of five hundred rupees',
        language: VoiceLanguage.english,
        confidence: 0.95,
        isFinal: true,
        timestamp: DateTime.now(),
      );

      expect(result.hasTranscript, isTrue);

      expect(result.confidencePercentage, closeTo(95, 0.0001));
    });

    test('Empty transcript is detected', () {
      final result = VoiceResult(
        transcript: '   ',
        language: VoiceLanguage.english,
        confidence: null,
        isFinal: false,
        timestamp: DateTime.now(),
      );

      expect(result.hasTranscript, isFalse);
    });

    test('Low confidence requires review', () {
      final result = VoiceResult(
        transcript: 'Five thousand',
        language: VoiceLanguage.english,
        confidence: 0.5,
        isFinal: true,
        timestamp: DateTime.now(),
      );

      expect(result.requiresReview, isTrue);
    });

    test('Missing confidence requires review', () {
      final result = VoiceResult(
        transcript: 'Five thousand',
        language: VoiceLanguage.english,
        confidence: null,
        isFinal: true,
        timestamp: DateTime.now(),
      );

      expect(result.confidencePercentage, isNull);

      expect(result.requiresReview, isTrue);
    });
  });
}
