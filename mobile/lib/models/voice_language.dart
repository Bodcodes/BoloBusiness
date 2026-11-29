enum VoiceLanguage { bengali, hindi, english }

extension VoiceLanguageExtension on VoiceLanguage {
  String get name {
    switch (this) {
      case VoiceLanguage.bengali:
        return 'Bengali';

      case VoiceLanguage.hindi:
        return 'Hindi';

      case VoiceLanguage.english:
        return 'English';
    }
  }

  String get nativeName {
    switch (this) {
      case VoiceLanguage.bengali:
        return 'বাংলা';

      case VoiceLanguage.hindi:
        return 'हिंदी';

      case VoiceLanguage.english:
        return 'English';
    }
  }

  String get localeId {
    switch (this) {
      case VoiceLanguage.bengali:
        return 'bn-IN';

      case VoiceLanguage.hindi:
        return 'hi-IN';

      case VoiceLanguage.english:
        return 'en-IN';
    }
  }

  String get languageCode {
    switch (this) {
      case VoiceLanguage.bengali:
        return 'bn';

      case VoiceLanguage.hindi:
        return 'hi';

      case VoiceLanguage.english:
        return 'en';
    }
  }

  String get greeting {
    switch (this) {
      case VoiceLanguage.bengali:
        return 'নমস্কার! কীভাবে সাহায্য করতে পারি?';

      case VoiceLanguage.hindi:
        return 'नमस्ते! मैं आपकी कैसे मदद कर सकता हूँ?';

      case VoiceLanguage.english:
        return 'Hello! How can I help your business?';
    }
  }

  String get listeningMessage {
    switch (this) {
      case VoiceLanguage.bengali:
        return 'শুনছি...';

      case VoiceLanguage.hindi:
        return 'सुन रहा हूँ...';

      case VoiceLanguage.english:
        return 'Listening...';
    }
  }

  String get exampleCommand {
    switch (this) {
      case VoiceLanguage.bengali:
        return 'আজ পাঁচ হাজার টাকার বিক্রি হয়েছে।';

      case VoiceLanguage.hindi:
        return 'आज पाँच हजार रुपये की बिक्री हुई।';

      case VoiceLanguage.english:
        return 'Today I made five thousand rupees in sales.';
    }
  }
}
