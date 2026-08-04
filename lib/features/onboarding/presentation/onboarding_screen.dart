import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/services/app_review_service.dart';
import '../../../core/theme/panjika_colors.dart';
import '../../../core/theme/panjika_fonts.dart';
import '../../profile/providers/profile_providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _languages = [
    _LanguageOption('hi', 'Hindi', 'हिन्दी'),
    _LanguageOption('bn', 'Bengali', 'বাংলা'),
    _LanguageOption('en', 'English', 'English'),
  ];

  String _language = 'hi';
  bool _saving = false;

  String _tr(String text) => AppLocalizations.tr(text, _language);

  Future<void> _continue() async {
    if (_saving) return;
    setState(() => _saving = true);
    HapticFeedback.mediumImpact();

    await ref
        .read(profileProvider.notifier)
        .completeOnboarding(
          language: _language,
          name: '',
          gender: '',
          dateOfBirth: DateTime(2000, 1, 1),
          timeOfBirth: null,
          birthTimeUnknown: true,
          placeOfBirth: 'Kolkata, West Bengal',
          zodiacSignName: 'Aries',
        );

    unawaited(AppReviewService.instance.requestAfterOnboarding());
    if (mounted) setState(() => _saving = false);
  }

  TextStyle _previewStyle(
    String code, {
    required double size,
    required FontWeight weight,
  }) {
    return PanjikaFonts.forLanguage(code, size: size, weight: weight);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: PanjikaColors.headerGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tr('Choose Your Language'),
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _tr("We'll show everything in your preferred language."),
                  style: GoogleFonts.poppins(
                    color: Colors.white.withValues(alpha: .78),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 28),
                Expanded(
                  child: ListView.separated(
                    itemCount: _languages.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final option = _languages[index];
                      final selected = _language == option.code;
                      return _LanguageTile(
                        option: option,
                        selected: selected,
                        previewStyle: _previewStyle(
                          option.code,
                          size: 26,
                          weight: FontWeight.w700,
                        ),
                        subtitleStyle: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: .62),
                        ),
                        onTap: () => setState(() => _language = option.code),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _continue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PanjikaColors.gold,
                      foregroundColor: const Color(0xFF090020),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.4),
                          )
                        : Text(
                            _tr('Continue'),
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageOption {
  final String code;
  final String label;
  final String nativeLabel;

  const _LanguageOption(this.code, this.label, this.nativeLabel);
}

class _LanguageTile extends StatelessWidget {
  final _LanguageOption option;
  final bool selected;
  final TextStyle previewStyle;
  final TextStyle subtitleStyle;
  final VoidCallback onTap;

  const _LanguageTile({
    required this.option,
    required this.selected,
    required this.previewStyle,
    required this.subtitleStyle,
    required this.onTap,
  });

  static const _assetByLanguage = {
    'hi': 'assets/delhi.webp',
    'bn': 'assets/howrah.jpg',
    'en': 'assets/india.jpeg',
  };

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: selected
                ? null
                : Border.all(
                    color: Colors.white.withValues(alpha: .14),
                  ),
            color: selected ? null : Colors.white.withValues(alpha: .08),
          ),
          child: selected ? _SelectedTileBody(
            option: option,
            imageAsset: _assetByLanguage[option.code]!,
            previewStyle: previewStyle,
            subtitleStyle: subtitleStyle,
          ) : _PlainTileBody(
            option: option,
            previewStyle: previewStyle,
            subtitleStyle: subtitleStyle,
          ),
        ),
      ),
    );
  }
}

class _PlainTileBody extends StatelessWidget {
  final _LanguageOption option;
  final TextStyle previewStyle;
  final TextStyle subtitleStyle;

  const _PlainTileBody({
    required this.option,
    required this.previewStyle,
    required this.subtitleStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  option.nativeLabel,
                  style: previewStyle.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(option.label, style: subtitleStyle),
              ],
            ),
          ),
          const Icon(
            Icons.radio_button_unchecked_rounded,
            color: Colors.white54,
            size: 24,
          ),
        ],
      ),
    );
  }
}

class _SelectedTileBody extends StatelessWidget {
  final _LanguageOption option;
  final String imageAsset;
  final TextStyle previewStyle;
  final TextStyle subtitleStyle;

  const _SelectedTileBody({
    required this.option,
    required this.imageAsset,
    required this.previewStyle,
    required this.subtitleStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            imageAsset,
            fit: BoxFit.cover,
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.58),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.nativeLabel,
                      style: previewStyle.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      option.label,
                      style: subtitleStyle.copyWith(
                        color: Colors.white.withValues(alpha: .82),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.check_circle_rounded,
                color: Colors.white,
                size: 24,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
