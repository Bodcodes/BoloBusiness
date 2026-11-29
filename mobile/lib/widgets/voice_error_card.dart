import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../providers/voice_provider.dart';

class VoiceErrorCard extends StatelessWidget {
  const VoiceErrorCard({super.key});

  @override
  Widget build(BuildContext context) {
    final voice = context.watch<VoiceProvider>();

    if (!voice.hasError) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),

        borderRadius: BorderRadius.circular(16),

        border: Border.all(color: const Color(0xFFFECACA)),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              const Icon(Icons.error_outline, color: AppColors.red),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  voice.errorMessage ?? 'Speech recognition failed.',

                  style: const TextStyle(
                    color: AppColors.red,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              IconButton(
                tooltip: 'Dismiss error',

                onPressed: voice.isBusy ? null : voice.clearError,

                icon: const Icon(Icons.close, size: 18),
              ),
            ],
          ),

          const SizedBox(height: 8),

          const Text(
            'You can still type your command manually.',

            style: TextStyle(color: AppColors.textDark, fontSize: 12),
          ),

          const SizedBox(height: 10),

          OutlinedButton.icon(
            onPressed: voice.isBusy ? null : () => voice.retry(),

            icon: const Icon(Icons.refresh),

            label: const Text('Try again'),

            style: OutlinedButton.styleFrom(foregroundColor: AppColors.red),
          ),
        ],
      ),
    );
  }
}
