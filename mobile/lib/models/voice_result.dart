import 'voice_language.dart';

class VoiceResult {
  final String transcript;
  final VoiceLanguage language;
  final double? confidence;
  final bool isFinal;
  final DateTime timestamp;

  const VoiceResult({
    required this.transcript,
    required this.language,
    required this.confidence,
    required this.isFinal,
    required this.timestamp,
  });

  bool get hasTranscript {
    return transcript.trim().isNotEmpty;
  }

  double? get confidencePercentage {
    if (confidence == null) return null;

    return confidence! * 100;
  }

  bool get requiresReview {
    return confidence == null || confidence! < 0.8;
  }

  Map<String, dynamic> toJson() {
    return {
      'transcript': transcript,
      'language': language.name,
      'confidence': confidence,
      'isFinal': isFinal,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
