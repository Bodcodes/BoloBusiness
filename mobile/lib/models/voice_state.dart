enum VoiceState {
  idle,
  initializing,
  ready,
  starting,
  listening,
  processing,
  completed,
  unavailable,
  error,
}

extension VoiceStateExtension on VoiceState {
  bool get isBusy {
    return this == VoiceState.initializing ||
        this == VoiceState.starting ||
        this == VoiceState.listening ||
        this == VoiceState.processing;
  }

  String get label {
    switch (this) {
      case VoiceState.idle:
        return 'Tap to Bolo';

      case VoiceState.initializing:
        return 'Initializing...';

      case VoiceState.ready:
        return 'Ready to listen';

      case VoiceState.starting:
        return 'Starting microphone...';

      case VoiceState.listening:
        return 'Listening...';

      case VoiceState.processing:
        return 'Processing speech...';

      case VoiceState.completed:
        return 'Transcript ready';

      case VoiceState.unavailable:
        return 'Speech unavailable';

      case VoiceState.error:
        return 'Something went wrong';
    }
  }
}
