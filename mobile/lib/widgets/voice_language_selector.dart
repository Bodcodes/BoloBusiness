import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';

import '../models/voice_language.dart';

import '../providers/voice_provider.dart';

class VoiceLanguageSelector extends StatelessWidget {
  const VoiceLanguageSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final voice = context.watch<VoiceProvider>();

    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Row(
            children: [
              Icon(Icons.language, color: AppColors.green),

              SizedBox(width: 10),

              Expanded(
                child: Text(
                  'Choose your language',

                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;

              final cardWidth = width < 280 ? width : (width - 16) / 3;

              return Wrap(
                spacing: 8,
                runSpacing: 8,

                children: VoiceLanguage.values
                    .map(
                      (language) => SizedBox(
                        width: cardWidth,

                        child: buildLanguageCard(voice, language),
                      ),
                    )
                    .toList(),
              );
            },
          ),

          const SizedBox(height: 12),

          Text(
            voice.isBusy
                ? 'Language cannot be changed '
                      'during an active session.'
                : 'Your language preference '
                      'will be remembered.',

            style: const TextStyle(color: AppColors.textLight, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget buildLanguageCard(VoiceProvider voice, VoiceLanguage language) {
    final selected = voice.selectedLanguage == language;

    final supported = voice.isLanguageSupported(language);

    final disabled = voice.isBusy;

    return Material(
      color: selected ? AppColors.lightGreen : AppColors.background,

      borderRadius: BorderRadius.circular(16),

      child: InkWell(
        borderRadius: BorderRadius.circular(16),

        onTap: disabled ? null : () => voice.setLanguage(language),

        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),

            border: Border.all(
              color: selected ? AppColors.green : const Color(0xFFE2E8F0),

              width: selected ? 1.5 : 1,
            ),
          ),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              Icon(
                selected ? Icons.check_circle : Icons.translate,

                color: selected ? AppColors.green : AppColors.textLight,

                size: 24,
              ),

              const SizedBox(height: 10),

              FittedBox(
                fit: BoxFit.scaleDown,

                child: Text(
                  language.nativeName,

                  style: TextStyle(
                    fontSize: 19,

                    fontWeight: FontWeight.bold,

                    color: selected ? AppColors.green : AppColors.navy,
                  ),
                ),
              ),

              const SizedBox(height: 5),

              Text(
                language.name,

                textAlign: TextAlign.center,

                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textLight,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                !supported
                    ? 'Text only'
                    : voice.hasLocaleInformation
                    ? 'Speech listed'
                    : 'Not verified',

                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: 10,

                  color: !supported ? AppColors.orange : AppColors.textLight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
