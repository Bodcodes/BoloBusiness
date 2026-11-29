import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../models/voice_state.dart';
import '../providers/voice_provider.dart';

class VoiceMicrophone extends StatefulWidget {
  const VoiceMicrophone({super.key});

  @override
  State<VoiceMicrophone> createState() => _VoiceMicrophoneState();
}

class _VoiceMicrophoneState extends State<VoiceMicrophone>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final voice = context.watch<VoiceProvider>();

    final listening = voice.isListening;

    final processing =
        voice.state == VoiceState.processing ||
        voice.state == VoiceState.initializing ||
        voice.state == VoiceState.starting;

    final enabled = listening || !voice.isBusy;

    if (listening && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!listening && _controller.isAnimating) {
      _controller.stop();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,

      children: [
        AnimatedBuilder(
          animation: _controller,

          builder: (context, child) {
            final pulse = listening ? _controller.value : 0.0;

            return SizedBox(
              width: 190,
              height: 190,

              child: Stack(
                alignment: Alignment.center,

                children: [
                  Container(
                    width: 170 + pulse * 20,
                    height: 170 + pulse * 20,

                    decoration: BoxDecoration(
                      shape: BoxShape.circle,

                      color: AppColors.green.withValues(alpha: 0.08),
                    ),
                  ),

                  Container(
                    width: 150 + pulse * 12,
                    height: 150 + pulse * 12,

                    decoration: BoxDecoration(
                      shape: BoxShape.circle,

                      color: AppColors.green.withValues(alpha: 0.14),
                    ),
                  ),

                  Material(
                    color: listening ? AppColors.red : AppColors.green,

                    shape: const CircleBorder(),

                    child: InkWell(
                      customBorder: const CircleBorder(),

                      onTap: enabled ? () => voice.toggleListening() : null,

                      child: Semantics(
                        button: true,

                        label: listening ? 'Stop listening' : 'Start listening',

                        child: SizedBox(
                          width: 115,
                          height: 115,

                          child: Center(
                            child: processing
                                ? const SizedBox(
                                    width: 35,
                                    height: 35,

                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 3,
                                    ),
                                  )
                                : Icon(
                                    listening
                                        ? Icons.stop_rounded
                                        : Icons.mic_rounded,

                                    size: 55,
                                    color: Colors.white,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),

        const SizedBox(height: 12),

        Text(
          voice.statusMessage,

          textAlign: TextAlign.center,

          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: AppColors.navy,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          listening
              ? 'Tap again to stop listening'
              : processing
              ? 'Please wait...'
              : 'Tap the microphone to speak',

          textAlign: TextAlign.center,

          style: const TextStyle(color: AppColors.textLight, fontSize: 13),
        ),

        if (listening) ...[
          const SizedBox(height: 20),

          buildSoundWave(voice.soundLevel),

          const SizedBox(height: 12),
        ],

        if (listening || voice.state == VoiceState.processing)
          TextButton.icon(
            onPressed: () => voice.cancelListening(),

            icon: const Icon(Icons.close),

            label: const Text('Cancel'),

            style: TextButton.styleFrom(foregroundColor: AppColors.red),
          ),
      ],
    );
  }

  Widget buildSoundWave(double soundLevel) {
    final level = (soundLevel / 10).clamp(0.0, 1.0).toDouble();

    return SizedBox(
      height: 48,

      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,

        children: List.generate(23, (index) {
          final distance = (index - 11).abs();

          final shape = 1 - distance / 12;

          final height = 6 + (36 * level * shape);

          return AnimatedContainer(
            duration: const Duration(milliseconds: 100),

            width: 4,

            height: height,

            margin: const EdgeInsets.symmetric(horizontal: 2),

            decoration: BoxDecoration(
              color: AppColors.green,

              borderRadius: BorderRadius.circular(10),
            ),
          );
        }),
      ),
    );
  }
}
