import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../models/voice_language.dart';
import '../providers/voice_provider.dart';

import '../widgets/voice_language_selector.dart';
import '../widgets/voice_microphone.dart';
import '../widgets/voice_transcript_card.dart';
import '../widgets/voice_example_card.dart';
import '../widgets/voice_error_card.dart';

class VoiceScreen extends StatelessWidget {
  const VoiceScreen({super.key});

  Future<void> reviewCommand(BuildContext context) async {
    final voice = context.read<VoiceProvider>();

    if (!voice.hasTranscript || voice.isBusy) {
      return;
    }

    final transcript = voice.transcript.trim();

    await showDialog<void>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),

          title: const Row(
            children: [
              Icon(Icons.fact_check_outlined, color: AppColors.green),

              SizedBox(width: 10),

              Expanded(child: Text('Review command')),
            ],
          ),

          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'Selected language',

                  style: TextStyle(color: AppColors.textLight, fontSize: 12),
                ),

                const SizedBox(height: 6),

                Text(
                  voice.selectedLanguage.nativeName,

                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  'Your command',

                  style: TextStyle(color: AppColors.textLight, fontSize: 12),
                ),

                const SizedBox(height: 8),

                Container(
                  width: double.infinity,

                  padding: const EdgeInsets.all(14),

                  decoration: BoxDecoration(
                    color: AppColors.background,

                    borderRadius: BorderRadius.circular(12),
                  ),

                  child: SelectableText(
                    transcript,

                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontSize: 16,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  'AI command interpretation will '
                  'be introduced in Phase 10. '
                  'No business records have been changed.',

                  style: TextStyle(color: AppColors.textLight, fontSize: 12),
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),

              child: const Text('Edit'),
            ),

            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),

              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final voice = context.watch<VoiceProvider>();

    return PopScope(
      canPop: !voice.isBusy,

      child: Scaffold(
        backgroundColor: AppColors.background,

        appBar: AppBar(
          title: const Text(
            'Bolo Assistant',

            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
            ),
          ),

          actions: [
            IconButton(
              tooltip: 'About voice recognition',

              icon: const Icon(Icons.info_outline),

              onPressed: () {
                showDialog<void>(
                  context: context,

                  builder: (context) => AlertDialog(
                    title: const Text('About voice recognition'),

                    content: const Text(
                      'BoloBusiness uses your device '
                      'or browser speech recognition '
                      'service.\n\n'
                      'Audio may be processed by an '
                      'external recognition service. '
                      'An internet connection may be '
                      'required.\n\n'
                      'Always review recognized text '
                      'before continuing. You can '
                      'also type commands manually.',
                    ),

                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),

                        child: const Text('Close'),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(width: 8),
          ],
        ),

        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),

              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),

                child: Column(
                  children: [
                    buildHeader(voice),

                    const SizedBox(height: 24),

                    const VoiceLanguageSelector(),

                    const SizedBox(height: 24),

                    const VoiceMicrophone(),

                    const SizedBox(height: 20),

                    const VoiceErrorCard(),

                    if (voice.hasError) const SizedBox(height: 16),

                    VoiceTranscriptCard(onReview: () => reviewCommand(context)),

                    const SizedBox(height: 20),

                    const VoiceExampleCard(),

                    const SizedBox(height: 24),

                    buildPrivacyNote(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildHeader(VoiceProvider voice) {
    return Column(
      children: [
        Container(
          width: 58,
          height: 58,

          decoration: BoxDecoration(
            color: AppColors.lightGreen,

            borderRadius: BorderRadius.circular(18),
          ),

          child: const Icon(
            Icons.record_voice_over_rounded,
            size: 30,
            color: AppColors.green,
          ),
        ),

        const SizedBox(height: 16),

        const Text(
          'Your Business. Your Language.',

          textAlign: TextAlign.center,

          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.navy,
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'Just speak.',

          style: TextStyle(
            fontSize: 17,
            color: AppColors.green,
            fontWeight: FontWeight.w500,
          ),
        ),

        const SizedBox(height: 12),

        Text(
          voice.selectedLanguage.greeting,

          textAlign: TextAlign.center,

          style: const TextStyle(color: AppColors.textLight, fontSize: 14),
        ),
      ],
    );
  }

  Widget buildPrivacyNote() {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Icon(Icons.privacy_tip_outlined, size: 17, color: AppColors.textLight),

        SizedBox(width: 8),

        Expanded(
          child: Text(
            'Microphone recognition starts only '
            'when requested. Your device or browser '
            'may process speech online. No financial '
            'records are saved from this screen.',

            textAlign: TextAlign.center,

            style: TextStyle(color: AppColors.textLight, fontSize: 11),
          ),
        ),
      ],
    );
  }
}
