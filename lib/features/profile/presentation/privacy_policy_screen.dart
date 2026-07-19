import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_art.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CosmicBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(
                        Icons.chevron_left_rounded,
                        color: AppColors.onBackground,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Privacy Policy',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body(
                          color: AppColors.onBackground,
                        ).copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
                const SizedBox(height: 10),
                _PolicyCard(
                  children: const [
                    _PolicyTitle('RashiOm Privacy Policy'),
                    _PolicyText('Last updated: 13 July 2026'),
                    _PolicyText(
                      'RashiOm provides horoscope, Rashi, Panchang, festival, and compatibility features. This policy explains what data the app uses and why.',
                    ),
                    _PolicyHeading('Information We Use'),
                    _PolicyText(
                      'The app may store your name, gender, birth date, birth time, birth place, selected language, notification preferences, and selected Rashi on your device.',
                    ),
                    _PolicyHeading('Astrology API Processing'),
                    _PolicyText(
                      'For Rashi, Panchang, and compatibility calculations, required birth or sign details may be sent to our protected Supabase Edge Function. The Edge Function calls the astrology provider without exposing the API key in the app.',
                    ),
                    _PolicyHeading('Local Storage'),
                    _PolicyText(
                      'Profile details and cached astrology results are saved locally on your device to reduce repeated API calls and improve speed.',
                    ),
                    _PolicyHeading('Ads'),
                    _PolicyText(
                      'The app uses Google Mobile Ads. Ads may use device or advertising signals according to Google policies and your device settings.',
                    ),
                    _PolicyHeading('Contact'),
                    _PolicyText(
                      'For privacy or support questions, contact souravdeb_nath@yahoo.com.',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PolicyCard extends StatelessWidget {
  final List<Widget> children;

  const _PolicyCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _PolicyTitle extends StatelessWidget {
  final String text;

  const _PolicyTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: AppTextStyles.heading3().copyWith(fontSize: 22)),
    );
  }
}

class _PolicyHeading extends StatelessWidget {
  final String text;

  const _PolicyHeading(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Text(
        text,
        style: AppTextStyles.body(
          color: AppColors.onBackground,
        ).copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _PolicyText extends StatelessWidget {
  final String text;

  const _PolicyText(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: AppTextStyles.bodySmall(
          color: AppColors.cream,
        ).copyWith(height: 1.45),
      ),
    );
  }
}
