import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/services/in_app_update_service.dart';
import '../../../core/theme/panjika_colors.dart';
import '../../profile/providers/profile_providers.dart';
import 'widgets/home_dashboard_sections.dart';
import 'widgets/panjika/panjika_feature_grid.dart';
import 'widgets/panjika/panjika_featured_card.dart';
import 'widgets/panjika/panjika_home_header.dart';
import 'widgets/rashiom_native_ad.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(profileProvider).language;

    return Scaffold(
      backgroundColor: PanjikaColors.pageBg,
      body: GodShortsFeedView(
        language: language,
        prefixSlivers: [
          SliverToBoxAdapter(
            child: PanjikaHomeHeader(
              onMenuTap: () => context.push('/home-menu'),
            ),
          ),
          const SliverToBoxAdapter(child: PanjikaFeatureGrid()),
        ],
        suffixSlivers: const [
          SliverToBoxAdapter(child: PanjikaShortcutRow()),
          SliverToBoxAdapter(child: SizedBox(height: 12)),
        ],
      ),
    );
  }
}

class HomeMenuScreen extends ConsumerWidget {
  const HomeMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final language = profile.language;
    final displayName = profile.name.trim().isEmpty
        ? AppLocalizations.tr('RashiOm User', language)
        : profile.name.trim();
    final rashi = AppLocalizations.zodiac(profile.zodiacSign.name, language);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F1F7),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _MenuProfileHeader(
              displayName: displayName,
              languageName: AppLocalizations.languageName(language),
              rashi: rashi,
              onBack: () => context.go('/'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                children: [
                  _QuickActionGrid(
                    language: language,
                    onUpdate: () => unawaited(_checkUpdate(context, language)),
                    onRate: _openRatePage,
                    onShare: () => _shareApp(context),
                    onNotifications: () => context.go('/notifications'),
                  ),
                  const SizedBox(height: 12),
                  const _MenuNativeAdCard(),
                  const SizedBox(height: 12),
                  _MenuSection(
                    title: AppLocalizations.tr('Account', language),
                    children: [
                      _DrawerTile(
                        icon: Icons.person_outline_rounded,
                        title: AppLocalizations.tr('User Details', language),
                        subtitle: AppLocalizations.tr(
                          'Edit name, birth details and rashi',
                          language,
                        ),
                        onTap: () => context.go('/profile'),
                      ),
                      _DrawerTile(
                        icon: Icons.language_rounded,
                        title: AppLocalizations.tr('Language', language),
                        subtitle: AppLocalizations.tr(
                          'Change app language',
                          language,
                        ),
                        onTap: () => _showLanguageSheet(context, ref, language),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _MenuSection(
                    title: AppLocalizations.tr('Support', language),
                    children: [
                      _DrawerTile(
                        icon: Icons.privacy_tip_outlined,
                        title: AppLocalizations.tr('Privacy', language),
                        subtitle: AppLocalizations.tr(
                          'How your data is used',
                          language,
                        ),
                        onTap: () => context.go('/privacy'),
                      ),
                      _DrawerTile(
                        icon: Icons.description_outlined,
                        title: AppLocalizations.tr(
                          'Terms & Conditions',
                          language,
                        ),
                        subtitle: AppLocalizations.tr(
                          'App usage and guidance terms',
                          language,
                        ),
                        onTap: () => _showTermsSheet(context, language),
                      ),
                      _DrawerTile(
                        icon: Icons.mail_outline_rounded,
                        title: AppLocalizations.tr('Contact Us', language),
                        subtitle: 'souravdeb_nath@yahoo.com',
                        onTap: () => unawaited(_sendMail('RashiOm Support')),
                      ),
                      _DrawerTile(
                        icon: Icons.bug_report_outlined,
                        title: AppLocalizations.tr('Report Bug', language),
                        subtitle: AppLocalizations.tr(
                          'Tell us what is not working',
                          language,
                        ),
                        onTap: () => unawaited(_sendMail('RashiOm Bug Report')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _AppVersionCard(language: language),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _checkUpdate(BuildContext context, String language) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.tr('Checking update...', language)),
      ),
    );
    final ready = await InAppUpdateService.instance.downloadFlexibleUpdate();
    if (!context.mounted) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.tr(
            ready
                ? 'Update downloaded and ready to install.'
                : 'You are using the latest version.',
            language,
          ),
        ),
        action: ready
            ? SnackBarAction(
                label: AppLocalizations.tr('Restart', language),
                onPressed: InAppUpdateService.instance.completeFlexibleUpdate,
              )
            : null,
      ),
    );
  }

  Future<void> _openRatePage() async {
    const packageName = 'com.rashiom.dailyrashifal';
    final marketUri = Uri.parse('market://details?id=$packageName');
    if (await launchUrl(marketUri, mode: LaunchMode.externalApplication)) {
      return;
    }
    await launchUrl(
      Uri.parse('https://play.google.com/store/apps/details?id=$packageName'),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> _shareApp(BuildContext context) async {
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        title: 'RashiOm',
        subject: 'RashiOm',
        text:
            'RashiOm - daily rashifal, panjika, kundli and bhakti videos.\nhttps://play.google.com/store/apps/details?id=com.rashiom.dailyrashifal',
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  void _showLanguageSheet(
    BuildContext context,
    WidgetRef ref,
    String language,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7DCEC),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              for (final code in AppLocalizations.supportedLanguageCodes)
                ListTile(
                  onTap: () async {
                    await ref
                        .read(profileProvider.notifier)
                        .updateLanguage(code);
                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                  },
                  leading: CircleAvatar(
                    backgroundColor: code == language
                        ? PanjikaColors.gold
                        : const Color(0xFFF7F0FA),
                    child: Text(
                      code.toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFF30183B),
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  title: Text(
                    AppLocalizations.languageName(code),
                    style: const TextStyle(
                      color: Color(0xFF30183B),
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  trailing: code == language
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: PanjikaColors.sundayRed,
                        )
                      : null,
                ),
            ],
          ),
        );
      },
    );
  }

  void _showTermsSheet(BuildContext context, String language) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * .78,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE7DCEC),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.tr('Terms & Conditions', language),
                    style: const TextStyle(
                      color: Color(0xFF30183B),
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppLocalizations.tr(
                      'RashiOm provides astrology, calendar, Panchang, compatibility, and devotional content for guidance and entertainment. Do not make medical, legal, financial, or life-changing decisions only from app answers. By using the app, you agree to use the information responsibly and accept that ads and third-party services may be shown.',
                      language,
                    ),
                    style: const TextStyle(
                      color: Color(0xFF66566F),
                      height: 1.45,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _sendMail(String subject) async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'souravdeb_nath@yahoo.com',
      queryParameters: {'subject': subject},
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _DrawerTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      dense: true,
      minLeadingWidth: 32,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF4D6),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: PanjikaColors.sundayRed, size: 20),
      ),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Color(0xFF30183B),
          fontSize: 15,
          fontWeight: FontWeight.w800,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF75667D),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: Color(0xFF9B8AA5),
      ),
    );
  }
}

class _MenuProfileHeader extends StatelessWidget {
  final String displayName;
  final String languageName;
  final String rashi;
  final VoidCallback onBack;

  const _MenuProfileHeader({
    required this.displayName,
    required this.languageName,
    required this.rashi,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        18,
        MediaQuery.paddingOf(context).top + 14,
        14,
        18,
      ),
      decoration: const BoxDecoration(gradient: PanjikaColors.headerGradient),
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 42),
              const Expanded(
                child: Text(
                  'RashiOm',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .16),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: .26),
                    width: 1.4,
                  ),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: Colors.white,
                  size: 42,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _HeaderChip(icon: Icons.auto_awesome, label: rashi),
                        _HeaderChip(
                          icon: Icons.language_rounded,
                          label: languageName,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeaderChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: .18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: PanjikaColors.gold, size: 14),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionGrid extends StatelessWidget {
  final String language;
  final VoidCallback onUpdate;
  final VoidCallback onRate;
  final VoidCallback onShare;
  final VoidCallback onNotifications;

  const _QuickActionGrid({
    required this.language,
    required this.onUpdate,
    required this.onRate,
    required this.onShare,
    required this.onNotifications,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      _QuickAction(
        icon: Icons.system_update_alt_rounded,
        label: AppLocalizations.tr('Update', language),
        onTap: onUpdate,
      ),
      _QuickAction(
        icon: Icons.star_rate_rounded,
        label: AppLocalizations.tr('Rate Us', language),
        onTap: onRate,
      ),
      _QuickAction(
        icon: Icons.ios_share_rounded,
        label: AppLocalizations.tr('Share App', language),
        onTap: onShare,
      ),
      _QuickAction(
        icon: Icons.notifications_active_outlined,
        label: AppLocalizations.tr('Updates', language),
        onTap: onNotifications,
      ),
    ];

    return GridView.builder(
      itemCount: items.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisExtent: 82,
        crossAxisSpacing: 8,
      ),
      itemBuilder: (context, index) => items[index],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF4D6),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: PanjikaColors.sundayRed, size: 19),
              ),
              const SizedBox(height: 7),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: const TextStyle(
                    color: Color(0xFF30183B),
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuNativeAdCard extends StatelessWidget {
  const _MenuNativeAdCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const RashiOmNativeAd.feedCompact(
        adUnitId: RashiOmNativeAd.topAdUnitId,
      ),
    );
  }
}

class _MenuSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _MenuSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFF7A6088),
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _AppVersionCard extends StatelessWidget {
  final String language;

  const _AppVersionCard({required this.language});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_rounded, color: PanjikaColors.gold),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppLocalizations.tr(
                'RashiOm is ready with daily insights, panjika and bhakti updates.',
                language,
              ),
              style: const TextStyle(
                color: Color(0xFF66566F),
                fontSize: 12,
                height: 1.35,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
