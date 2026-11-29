import 'dart:async';

import 'package:flutter/material.dart';

import '../models/voice_language.dart';
import '../models/voice_result.dart';
import '../models/voice_state.dart';

import '../services/voice_service.dart';
import '../services/voice_preferences_service.dart';

class VoiceProvider extends ChangeNotifier {
  final VoiceService _voiceService = VoiceService();

  final VoicePreferencesService _preferences = VoicePreferencesService();

  VoiceLanguage _selectedLanguage = VoiceLanguage.english;

  VoiceState _state = VoiceState.idle;

  VoiceResult? _lastResult;

  String _transcript = '';

  String? _errorMessage;

  double _soundLevel = 0;

  bool _disposed = false;

  bool _operationInProgress = false;

  int _sessionId = 0;

  Timer? _completionTimer;

  // =====================================
  // GETTERS
  // =====================================

  VoiceLanguage get selectedLanguage => _selectedLanguage;

  VoiceState get state => _state;

  VoiceResult? get lastResult => _lastResult;

  String get transcript => _transcript;

  String? get errorMessage => _errorMessage;

  double get soundLevel => _soundLevel;

  bool get isInitialized => _voiceService.isInitialized;

  bool get isListening => _state == VoiceState.listening;

  bool get isBusy => _state.isBusy || _operationInProgress;

  bool get hasTranscript => _transcript.trim().isNotEmpty;

  bool get hasError => _errorMessage != null;

  double? get confidence => _lastResult?.confidence;

  double? get confidencePercentage => _lastResult?.confidencePercentage;

  // Every transcript requires review before
  // being converted into a business action.

  bool get requiresReview => hasTranscript;

  List<VoiceLanguage> get supportedLanguages =>
      _voiceService.supportedLanguages;

  bool get hasLocaleInformation => _voiceService.availableLocales.isNotEmpty;

  bool isLanguageSupported(VoiceLanguage language) {
    if (!hasLocaleInformation) {
      return true;
    }

    return _voiceService.supportsLanguage(language);
  }

  // =====================================
  // SAFE STATE UPDATES
  // =====================================

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  void _setState(VoiceState state) {
    if (_disposed) return;

    _state = state;

    _notify();
  }

  // =====================================
  // LOAD SAVED LANGUAGE
  // =====================================

  Future<void> loadPreferences() async {
    try {
      final language = await _preferences.loadLanguage();

      if (_disposed) return;

      _selectedLanguage = language;

      _notify();
    } catch (_) {
      if (_disposed) return;

      _selectedLanguage = VoiceLanguage.english;

      _notify();
    }
  }

  // =====================================
  // CHANGE LANGUAGE
  // =====================================

  Future<void> setLanguage(VoiceLanguage language) async {
    if (_disposed || isBusy) return;

    if (_selectedLanguage == language) {
      return;
    }

    _operationInProgress = true;

    _notify();

    try {
      await _preferences.saveLanguage(language);

      if (_disposed) return;

      _selectedLanguage = language;

      _sessionId++;

      _transcript = '';

      _lastResult = null;

      _errorMessage = null;

      _soundLevel = 0;

      _state = isInitialized ? VoiceState.ready : VoiceState.idle;
    } catch (_) {
      if (_disposed) return;

      _errorMessage = 'Could not save language preference.';

      _state = VoiceState.error;
    } finally {
      _operationInProgress = false;

      _notify();
    }
  }

  // =====================================
  // INITIALIZE SPEECH RECOGNITION
  // =====================================

  Future<bool> initialize() async {
    if (_disposed || _operationInProgress) {
      return false;
    }

    if (isInitialized) {
      return true;
    }

    _operationInProgress = true;

    _errorMessage = null;

    _setState(VoiceState.initializing);

    try {
      final available = await _voiceService.initialize(
        onStatus: _handleStatus,

        onError: _handleError,
      );

      if (_disposed) return false;

      if (available) {
        _errorMessage = null;

        _setState(VoiceState.ready);

        return true;
      }

      _errorMessage ??=
          'Speech recognition is unavailable. '
          'You can type your command instead.';

      _setState(VoiceState.unavailable);

      return false;
    } catch (_) {
      if (_disposed) return false;

      _errorMessage = 'Could not initialize speech recognition.';

      _setState(VoiceState.error);

      return false;
    } finally {
      _operationInProgress = false;

      _notify();
    }
  }

  // =====================================
  // START LISTENING
  // =====================================

  Future<void> startListening() async {
    if (_disposed || isBusy) return;

    if (!isInitialized) {
      final initialized = await initialize();

      if (!initialized || _disposed) {
        return;
      }
    }

    if (isBusy) return;

    if (!isLanguageSupported(_selectedLanguage)) {
      _errorMessage =
          '${_selectedLanguage.nativeName} '
          'speech recognition is unavailable '
          'on this device.';

      _setState(VoiceState.error);

      return;
    }

    _operationInProgress = true;

    _completionTimer?.cancel();

    final currentSession = ++_sessionId;

    _transcript = '';

    _lastResult = null;

    _errorMessage = null;

    _soundLevel = 0;

    _setState(VoiceState.starting);

    try {
      await _voiceService.startListening(
        language: _selectedLanguage,

        onResult: (result) {
          if (_disposed || currentSession != _sessionId) {
            return;
          }

          _handleResult(result);
        },

        onSoundLevel: (level) {
          if (_disposed || currentSession != _sessionId || !level.isFinite) {
            return;
          }

          if (_state != VoiceState.listening && _state != VoiceState.starting) {
            return;
          }

          _soundLevel = level;

          _notify();
        },
      );

      if (_disposed || currentSession != _sessionId) {
        return;
      }

      if (_state == VoiceState.starting) {
        if (_voiceService.isListening) {
          _setState(VoiceState.listening);
        } else {
          _scheduleCompletion();
        }
      }
    } catch (error) {
      if (_disposed || currentSession != _sessionId) {
        return;
      }

      _errorMessage = error is StateError
          ? error.message.toString()
          : 'Could not start the microphone. '
                'Please try again.';

      _soundLevel = 0;

      _setState(VoiceState.error);
    } finally {
      _operationInProgress = false;

      _notify();
    }
  }

  // =====================================
  // HANDLE RECOGNIZED SPEECH
  // =====================================

  void _handleResult(VoiceResult result) {
    if (_disposed) return;

    if (_state != VoiceState.starting &&
        _state != VoiceState.listening &&
        _state != VoiceState.processing) {
      return;
    }

    if (result.hasTranscript) {
      _lastResult = result;

      _transcript = result.transcript;
    }

    if (result.isFinal) {
      _completionTimer?.cancel();

      _soundLevel = 0;

      _setState(hasTranscript ? VoiceState.completed : VoiceState.ready);
    } else {
      _notify();
    }
  }

  // =====================================
  // HANDLE RECOGNITION STATUS
  // =====================================

  void _handleStatus(String status) {
    if (_disposed) return;

    switch (status) {
      case 'listening':
        if (_state == VoiceState.starting || _state == VoiceState.listening) {
          _setState(VoiceState.listening);
        }

        break;

      case 'notListening':
      case 'done':
        if (_state == VoiceState.starting ||
            _state == VoiceState.listening ||
            _state == VoiceState.processing) {
          _scheduleCompletion();
        }

        break;
    }
  }

  // Allow a short grace period for the final
  // transcript to arrive after listening stops.

  void _scheduleCompletion() {
    if (_disposed) return;

    _completionTimer?.cancel();

    final currentSession = _sessionId;

    _soundLevel = 0;

    _setState(VoiceState.processing);

    _completionTimer = Timer(const Duration(milliseconds: 1500), () {
      if (_disposed ||
          currentSession != _sessionId ||
          _state != VoiceState.processing) {
        return;
      }

      _setState(hasTranscript ? VoiceState.completed : VoiceState.ready);
    });
  }

  // =====================================
  // HANDLE RECOGNITION ERRORS
  // =====================================

  void _handleError(String error) {
    if (_disposed) return;

    if (_state != VoiceState.initializing &&
        _state != VoiceState.starting &&
        _state != VoiceState.listening &&
        _state != VoiceState.processing) {
      return;
    }

    _completionTimer?.cancel();

    _sessionId++;

    _errorMessage = _voiceService.friendlyError(error);

    _soundLevel = 0;

    _setState(VoiceState.error);
  }

  // =====================================
  // STOP LISTENING
  // =====================================

  Future<void> stopListening() async {
    if (_disposed || _operationInProgress || !isListening) {
      return;
    }

    _operationInProgress = true;

    _setState(VoiceState.processing);

    try {
      await _voiceService.stopListening();

      if (_disposed) return;

      if (_state == VoiceState.processing) {
        _scheduleCompletion();
      }
    } catch (_) {
      if (_disposed) return;

      _errorMessage = 'Could not stop speech recognition.';

      _setState(VoiceState.error);
    } finally {
      _operationInProgress = false;

      _notify();
    }
  }

  // =====================================
  // CANCEL LISTENING
  // =====================================

  Future<void> cancelListening() async {
    if (_disposed || _operationInProgress) {
      return;
    }

    _operationInProgress = true;

    _sessionId++;

    _completionTimer?.cancel();

    try {
      await _voiceService.cancelListening();

      if (_disposed) return;

      _transcript = '';

      _lastResult = null;

      _errorMessage = null;

      _soundLevel = 0;

      _setState(isInitialized ? VoiceState.ready : VoiceState.idle);
    } catch (_) {
      if (_disposed) return;

      _errorMessage = 'Could not cancel speech recognition.';

      _setState(VoiceState.error);
    } finally {
      _operationInProgress = false;

      _notify();
    }
  }

  // =====================================
  // MICROPHONE TOGGLE
  // =====================================

  Future<void> toggleListening() async {
    if (_disposed || _operationInProgress) {
      return;
    }

    if (isListening) {
      await stopListening();
    } else if (!isBusy) {
      await startListening();
    }
  }

  // =====================================
  // MANUAL TEXT INPUT
  // =====================================

  void setManualTranscript(String text) {
    if (_disposed || isBusy) return;

    _sessionId++;

    _completionTimer?.cancel();

    _transcript = text;

    // Edited or manually entered text must not
    // inherit the speech confidence score.

    _lastResult = null;

    _errorMessage = null;

    _soundLevel = 0;

    _setState(text.trim().isEmpty ? VoiceState.ready : VoiceState.completed);
  }

  // =====================================
  // CLEAR TRANSCRIPT
  // =====================================

  void clearTranscript() {
    if (_disposed || isBusy) return;

    _sessionId++;

    _completionTimer?.cancel();

    _transcript = '';

    _lastResult = null;

    _errorMessage = null;

    _soundLevel = 0;

    _setState(isInitialized ? VoiceState.ready : VoiceState.idle);
  }

  // =====================================
  // CLEAR ERROR
  // =====================================

  void clearError() {
    if (_disposed || isBusy) return;

    _errorMessage = null;

    _setState(
      hasTranscript
          ? VoiceState.completed
          : isInitialized
          ? VoiceState.ready
          : VoiceState.idle,
    );
  }

  // =====================================
  // RETRY
  // =====================================

  Future<void> retry() async {
    if (_disposed || isBusy) return;

    clearError();

    await startListening();
  }

  // =====================================
  // LOCALIZED STATUS MESSAGE
  // =====================================

  String get statusMessage {
    if (_state == VoiceState.listening) {
      return _selectedLanguage.listeningMessage;
    }

    if (_state == VoiceState.completed) {
      switch (_selectedLanguage) {
        case VoiceLanguage.bengali:
          return 'আপনার কথা যাচাই করুন';

        case VoiceLanguage.hindi:
          return 'अपने शब्दों की जाँच करें';

        case VoiceLanguage.english:
          return 'Review your transcript';
      }
    }

    if (_state == VoiceState.idle || _state == VoiceState.ready) {
      switch (_selectedLanguage) {
        case VoiceLanguage.bengali:
          return 'কথা বলতে ট্যাপ করুন';

        case VoiceLanguage.hindi:
          return 'बोलने के लिए टैप करें';

        case VoiceLanguage.english:
          return 'Tap to Bolo';
      }
    }

    return _state.label;
  }

  // =====================================
  // CLEANUP
  // =====================================

  Future<void> _releaseMicrophone() async {
    try {
      await _voiceService.cancelListening();
    } catch (_) {
      // Cleanup errors must not notify
      // a disposed provider.
    }
  }

  @override
  void dispose() {
    _disposed = true;

    _sessionId++;

    _completionTimer?.cancel();

    unawaited(_releaseMicrophone());

    super.dispose();
  }
}
