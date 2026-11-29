import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../models/voice_language.dart';
import '../providers/voice_provider.dart';

class VoiceExampleCard extends StatelessWidget {
  const VoiceExampleCard({super.key});

  List<String> getExamples(VoiceLanguage language) {
    switch (language) {
      case VoiceLanguage.bengali:
        return [
          'আজ পাঁচ হাজার টাকার বিক্রি হয়েছে।',
          'আজ পাঁচশো টাকা খরচ হয়েছে।',
          'অমিত তিনশো টাকা বাকিতে নিয়েছে।',
          'দশ প্যাকেট বিস্কুট স্টকে যোগ করো।',
          'আজকের মোট বিক্রি কত?',
        ];

      case VoiceLanguage.hindi:
        return [
          'आज पाँच हजार रुपये की बिक्री हुई।',
          'आज पाँच सौ रुपये खर्च हुए।',
          'अमित ने तीन सौ रुपये उधार लिए।',
          'स्टॉक में दस पैकेट बिस्कुट जोड़ो।',
          'आज की कुल बिक्री कितनी हुई?',
        ];

      case VoiceLanguage.english:
        return [
          'Today I made five thousand rupees in sales.',
          'Record an expense of five hundred rupees.',
          'Amit bought goods worth three hundred rupees on credit.',
          'Add ten packets of biscuits to stock.',
          'What were my total sales today?',
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final voice = context.watch<VoiceProvider>();

    final examples = getExamples(voice.selectedLanguage);

    const icons = [
      Icons.payments_outlined,
      Icons.receipt_long_outlined,
      Icons.people_outline,
      Icons.inventory_2_outlined,
      Icons.bar_chart_outlined,
    ];

    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Row(
            children: [
              Icon(Icons.lightbulb_outline, color: AppColors.orange),

              SizedBox(width: 10),

              Expanded(
                child: Text(
                  'Try saying',

                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          const Text(
            'Tap an example to try it as text.',

            style: TextStyle(color: AppColors.textLight, fontSize: 12),
          ),

          const SizedBox(height: 14),

          ...List.generate(
            examples.length,
            (index) => Padding(
              padding: const EdgeInsets.only(bottom: 8),

              child: Material(
                color: AppColors.background,

                borderRadius: BorderRadius.circular(12),

                child: InkWell(
                  borderRadius: BorderRadius.circular(12),

                  onTap: voice.isBusy
                      ? null
                      : () => voice.setManualTranscript(examples[index]),

                  child: Padding(
                    padding: const EdgeInsets.all(14),

                    child: Row(
                      children: [
                        Icon(icons[index], color: AppColors.green, size: 21),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Text(
                            examples[index],

                            style: const TextStyle(
                              color: AppColors.textDark,
                              fontSize: 13,
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        const Icon(
                          Icons.arrow_outward,
                          color: AppColors.textLight,
                          size: 17,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
