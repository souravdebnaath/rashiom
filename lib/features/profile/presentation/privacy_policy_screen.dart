import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/rashiom_design.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CreamScaffold(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RashiOmTopBar(onBack: () => Navigator.maybePop(context)),
            const SizedBox(height: 8),
            const OrnateTitle(
              title: 'Privacy Policy',
              subtitle: 'How RashiOm protects your information',
              icon: Icons.privacy_tip_outlined,
            ),
            const SizedBox(height: 20),
            const _PolicyCard(
              children: [
                _PolicyTitle('RashiOm Privacy Policy'),
                _PolicyText('Last updated: 13 July 2026', accent: true),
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
    );
  }
}

class _PolicyCard extends StatelessWidget {
  final List<Widget> children;

  const _PolicyCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return CreamCard(
      padding: const EdgeInsets.all(18),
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
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.gold.withValues(alpha: 0.14),
              border: Border.all(color: rashiOmLine),
            ),
            child: const Icon(
              Icons.shield_outlined,
              color: rashiOmGold,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.heading3(
                color: rashiOmInk,
              ).copyWith(fontSize: 20, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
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
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: rashiOmGold,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.body(
                color: rashiOmInk,
              ).copyWith(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}

class _PolicyText extends StatelessWidget {
  final String text;
  final bool accent;

  const _PolicyText(this.text, {this.accent = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style:
            AppTextStyles.bodySmall(
              color: accent ? rashiOmGold : AppColors.mutedInk,
            ).copyWith(
              height: 1.55,
              fontWeight: accent ? FontWeight.w700 : FontWeight.w400,
            ),
      ),
    );
  }
}
