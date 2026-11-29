import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../providers/voice_provider.dart';

class VoiceTranscriptCard extends StatefulWidget {
  final VoidCallback onReview;

  const VoiceTranscriptCard({super.key, required this.onReview});

  @override
  State<VoiceTranscriptCard> createState() => _VoiceTranscriptCardState();
}

class _VoiceTranscriptCardState extends State<VoiceTranscriptCard> {
  final TextEditingController _controller = TextEditingController();

  VoiceProvider? _voice;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final provider = context.read<VoiceProvider>();

    if (_voice != provider) {
      _voice?.removeListener(_syncTranscript);

      _voice = provider;

      _voice?.addListener(_syncTranscript);

      _syncTranscript();
    }
  }

  void _syncTranscript() {
    final transcript = _voice?.transcript ?? '';

    if (_controller.text != transcript) {
      _controller.value = TextEditingValue(
        text: transcript,

        selection: TextSelection.collapsed(offset: transcript.length),
      );
    }
  }

  @override
  void dispose() {
    _voice?.removeListener(_syncTranscript);

    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final voice = context.watch<VoiceProvider>();

    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              const Icon(Icons.description_outlined, color: AppColors.green),

              const SizedBox(width: 10),

              const Expanded(
                child: Text(
                  'Your transcript',

                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
              ),

              IconButton(
                tooltip: 'Clear transcript',

                onPressed: voice.hasTranscript && !voice.isBusy
                    ? voice.clearTranscript
                    : null,

                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),

          const SizedBox(height: 12),

          TextField(
            controller: _controller,

            readOnly: voice.isBusy,

            minLines: 3,

            maxLines: 6,

            onChanged: voice.setManualTranscript,

            decoration: InputDecoration(
              hintText: 'Speak or type your business command...',

              filled: true,

              fillColor: AppColors.background,

              contentPadding: const EdgeInsets.all(16),

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),

                borderSide: BorderSide.none,
              ),

              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),

                borderSide: const BorderSide(color: AppColors.green),
              ),
            ),
          ),

          if (voice.confidencePercentage != null && !voice.isBusy) ...[
            const SizedBox(height: 16),

            buildConfidenceIndicator(voice.confidencePercentage!),
          ],

          if (voice.hasTranscript && !voice.isBusy) ...[
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(12),

              decoration: BoxDecoration(
                color: AppColors.lightGreen,

                borderRadius: BorderRadius.circular(12),
              ),

              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    color: AppColors.green,
                    size: 20,
                  ),

                  SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      'Review the transcript carefully. '
                      'Check names, quantities and '
                      'financial amounts before continuing.',

                      style: TextStyle(color: AppColors.navy, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,

            child: FilledButton.icon(
              onPressed: voice.hasTranscript && !voice.isBusy
                  ? widget.onReview
                  : null,

              icon: const Icon(Icons.arrow_forward),

              label: const Text('Review command'),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildConfidenceIndicator(double percentage) {
    final color = percentage >= 80
        ? AppColors.green
        : percentage >= 60
        ? AppColors.orange
        : AppColors.red;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Recognition confidence',

                style: TextStyle(color: AppColors.textLight, fontSize: 12),
              ),
            ),

            Text(
              '${percentage.toStringAsFixed(1)}%',

              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),

        const SizedBox(height: 8),

        ClipRRect(
          borderRadius: BorderRadius.circular(10),

          child: LinearProgressIndicator(
            value: (percentage / 100).clamp(0.0, 1.0).toDouble(),

            minHeight: 7,

            backgroundColor: AppColors.background,

            color: color,
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'Confidence is an estimate, '
          'not a guarantee of accuracy.',

          style: TextStyle(color: AppColors.textLight, fontSize: 11),
        ),
      ],
    );
  }
}
