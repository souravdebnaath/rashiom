import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_art.dart';
import '../../../core/widgets/panjika_scaffold.dart';
import '../../../core/theme/panjika_colors.dart';
import '../../../core/widgets/rashiom_design.dart';
import '../../home/presentation/widgets/rashiom_native_ad.dart';
import '../../profile/data/models/user_profile.dart';
import '../../profile/providers/profile_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final notifier = ref.read(profileProvider.notifier);
    final language = profile.language;

    return PanjikaPageScaffold(
      title: AppLocalizations.tr('Settings', language),
      actions: [
        IconButton(
          onPressed: () => _showEditProfileSheet(context, ref, profile),
          icon: const Icon(Icons.edit_outlined, color: Colors.white),
        ),
      ],
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          children: [
            _ProfileHero(profile: profile, language: language),
            const SizedBox(height: 16),
            const RashiOmNativeAd(height: 156),
            const SizedBox(height: 22),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                AppLocalizations.tr('Personal Details', language),
                style: AppTextStyles.body(
                  color: PanjikaColors.ink,
                ).copyWith(fontSize: 17, fontWeight: FontWeight.w900),
              ),
            ),
            const SizedBox(height: 10),
            _MenuGroup(
              children: [
                _MenuRow(
                  icon: Icons.cake_outlined,
                  title: AppLocalizations.tr('Birth Details', language),
                  value: _birthDetails(profile),
                ),
                _MenuRow(
                  icon: Icons.person_outline_rounded,
                  title: AppLocalizations.tr('Gender', language),
                  value: profile.gender,
                ),
                  _MenuRow(
                    icon: Icons.location_city_outlined,
                    title: AppLocalizations.tr('Birth City', language),
                    value: profile.placeOfBirth ?? '',
                  ),
                  _MenuRow(
                    icon: Icons.language_rounded,
                    title: AppLocalizations.tr('Language', language),
                    value: AppLocalizations.languageName(profile.language),
                    onTap: () => _showLanguageSheet(
                      context,
                      profile.language,
                      notifier.updateLanguage,
                    ),
                  ),
                  _MenuRow(
                    icon: Icons.privacy_tip_outlined,
                    title: AppLocalizations.tr('Privacy', language),
                    value: '',
                    onTap: () => context.push('/privacy'),
                  ),
                  _MenuRow(
                    icon: Icons.mail_outline_rounded,
                    title: AppLocalizations.tr('Contact Us', language),
                    value: '',
                    onTap: () => _contactSupport(profile),
                  ),
                  _MenuRow(
                    icon: Icons.logout_rounded,
                    title: AppLocalizations.tr('Logout', language),
                    value: '',
                    danger: true,
                    onTap: () => _confirmLogout(context, ref),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditProfileSheet(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
  ) async {
    final nameController = TextEditingController(text: profile.name);
    final placeController = TextEditingController(text: profile.placeOfBirth);
    var gender = profile.gender.isEmpty ? 'Male' : profile.gender;
    var dob = profile.dateOfBirth;
    var time = profile.timeOfBirth;
    var unknownTime = profile.birthTimeUnknown;
    var saving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: rashiOmCream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            Future<void> pickDate() async {
              final picked = await showDatePicker(
                context: context,
                initialDate: dob,
                firstDate: DateTime(1900),
                lastDate: DateTime.now(),
              );
              if (picked != null) setSheetState(() => dob = picked);
            }

            Future<void> pickTime() async {
              final picked = await showTimePicker(
                context: context,
                initialTime: time ?? const TimeOfDay(hour: 6, minute: 0),
              );
              if (picked != null) {
                setSheetState(() {
                  time = picked;
                  unknownTime = false;
                });
              }
            }

            Future<void> save() async {
              final name = nameController.text.trim();
              final place = placeController.text.trim();
              if (name.isEmpty || place.isEmpty) return;
              setSheetState(() => saving = true);
              await ref
                  .read(profileProvider.notifier)
                  .updateProfile(
                    name: name,
                    gender: gender,
                    dateOfBirth: dob,
                    timeOfBirth: unknownTime ? null : time,
                    birthTimeUnknown: unknownTime,
                    placeOfBirth: place,
                  );
              if (context.mounted) Navigator.pop(context);
            }

            final bottom = MediaQuery.viewInsetsOf(context).bottom;
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(18, 14, 18, 18 + bottom),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppLocalizations.tr('Edit Profile', profile.language),
                        style: AppTextStyles.body(
                          color: rashiOmInk,
                        ).copyWith(fontWeight: FontWeight.w900, fontSize: 20),
                      ),
                      const SizedBox(height: 16),
                      _EditField(
                        controller: nameController,
                        label: AppLocalizations.tr('Name', profile.language),
                        icon: Icons.person_outline_rounded,
                      ),
                      const SizedBox(height: 10),
                      _EditField(
                        controller: placeController,
                        label: AppLocalizations.tr(
                          'Birth City',
                          profile.language,
                        ),
                        icon: Icons.location_city_outlined,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: ['Male', 'Female', 'Other']
                            .map(
                              (item) => Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  child: ChoiceChip(
                                    label: Text(
                                      AppLocalizations.tr(
                                        item,
                                        profile.language,
                                      ),
                                    ),
                                    selected: gender == item,
                                    selectedColor: AppColors.goldLight,
                                    backgroundColor: Colors.white,
                                    side: const BorderSide(color: rashiOmLine),
                                    labelStyle: const TextStyle(
                                      color: rashiOmInk,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    onSelected: (_) =>
                                        setSheetState(() => gender = item),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 12),
                      _EditActionRow(
                        icon: Icons.cake_outlined,
                        title: AppLocalizations.tr(
                          'Birth date',
                          profile.language,
                        ),
                        value: '${dob.day}/${dob.month}/${dob.year}',
                        onTap: pickDate,
                      ),
                      _EditActionRow(
                        icon: Icons.schedule_rounded,
                        title: AppLocalizations.tr(
                          'Birth time',
                          profile.language,
                        ),
                        value: unknownTime || time == null
                            ? AppLocalizations.tr(
                                'I don\'t know',
                                profile.language,
                              )
                            : '${time!.hour.toString().padLeft(2, '0')}:${time!.minute.toString().padLeft(2, '0')}',
                        onTap: pickTime,
                      ),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: unknownTime,
                        onChanged: (value) =>
                            setSheetState(() => unknownTime = value ?? false),
                        title: Text(
                          AppLocalizations.tr(
                            'I don\'t know',
                            profile.language,
                          ),
                          style: AppTextStyles.bodySmall(color: rashiOmInk),
                        ),
                      ),
                      const SizedBox(height: 10),
                      GoldActionButton(
                        icon: saving ? null : Icons.check_rounded,
                        onPressed: saving ? null : save,
                        label: saving
                            ? AppLocalizations.tr('Saving', profile.language)
                            : AppLocalizations.tr(
                                'Save Changes',
                                profile.language,
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    nameController.dispose();
    placeController.dispose();
  }

  Future<void> _contactSupport(UserProfile profile) async {
    final dob =
        '${profile.dateOfBirth.day}/${profile.dateOfBirth.month}/${profile.dateOfBirth.year}';
    final time = profile.birthTimeUnknown || profile.timeOfBirth == null
        ? 'Unknown'
        : '${profile.timeOfBirth!.hour.toString().padLeft(2, '0')}:${profile.timeOfBirth!.minute.toString().padLeft(2, '0')}';
    final body = Uri.encodeComponent('''
Name: ${profile.name}
Gender: ${profile.gender}
Rashi: ${profile.zodiacSign.name}
Birth date: $dob
Birth time: $time
Birth place: ${profile.placeOfBirth ?? ''}
Language: ${profile.language}

Message:
''');
    final subject = Uri.encodeComponent('RashiOm Support');
    final uri = Uri.parse(
      'mailto:souravdeb_nath@yahoo.com?subject=$subject&body=$body',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final language = ref.read(profileProvider).language;
    final logout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: rashiOmCream,
        title: Text(
          AppLocalizations.tr('Logout', language),
          style: const TextStyle(color: rashiOmInk),
        ),
        content: Text(
          AppLocalizations.tr('Logout and restart onboarding?', language),
          style: TextStyle(color: rashiOmInk.withValues(alpha: 0.72)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.tr('Cancel', language)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.tr('Logout', language)),
          ),
        ],
      ),
    );
    if (logout != true) return;
    await ref.read(profileProvider.notifier).logout();
    if (context.mounted) context.go('/');
  }

  String _birthDetails(UserProfile profile) {
    final dob =
        '${profile.dateOfBirth.day}/${profile.dateOfBirth.month}/${profile.dateOfBirth.year}';
    if (profile.birthTimeUnknown) return '$dob, time unknown';
    final time = profile.timeOfBirth;
    if (time == null) return dob;
    final minute = time.minute.toString().padLeft(2, '0');
    return '$dob, ${time.hour}:$minute';
  }

  void _showLanguageSheet(
    BuildContext context,
    String selected,
    Future<void> Function(String code) onSelect,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: rashiOmCream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 14),
                for (final code in AppLocalizations.supportedLanguageCodes)
                  ListTile(
                    onTap: () async {
                      await onSelect(code);
                      if (context.mounted) Navigator.pop(context);
                    },
                    leading: CircleAvatar(
                      backgroundColor: code == selected
                          ? AppColors.primary
                          : AppColors.glassBackground,
                      child: Text(
                        code.toUpperCase(),
                        style: const TextStyle(
                          color: rashiOmInk,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    title: Text(
                      AppLocalizations.languageName(code),
                      style: AppTextStyles.body(
                        color: rashiOmInk,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                    trailing: code == selected
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.gold,
                          )
                        : null,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  final String language;
  final VoidCallback onEdit;

  const _Header({required this.language, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.chevron_left_rounded, color: rashiOmInk),
          ),
          Expanded(
            child: Text(
              AppLocalizations.tr('Profile', language),
              textAlign: TextAlign.center,
              style: AppTextStyles.body(
                color: rashiOmInk,
              ).copyWith(fontWeight: FontWeight.w900, fontSize: 18),
            ),
          ),
          IconButton(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, color: rashiOmInk, size: 21),
          ),
        ],
      ),
    );
  }
}

class _ProfileHero extends StatelessWidget {
  final UserProfile profile;
  final String language;

  const _ProfileHero({required this.profile, required this.language});

  @override
  Widget build(BuildContext context) {
    return CreamCard(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
      radius: 24,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: -36,
            top: -52,
            child: Opacity(
              opacity: 0.07,
              child: Text(
                profile.zodiacSign.symbol,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 164,
                  height: 1,
                ),
              ),
            ),
          ),
          Column(
            children: [
              RashiIcon(
                symbol: profile.zodiacSign.symbol,
                assetPath: profile.zodiacSign.iconAsset,
                size: 104,
                filled: false,
                foreground: AppColors.primary,
              ),
              const SizedBox(height: 14),
              Text(
                profile.name,
                textAlign: TextAlign.center,
                style: AppTextStyles.heading3(
                  color: rashiOmInk,
                ).copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: rashiOmLine),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      profile.zodiacSign.symbol,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      AppLocalizations.zodiac(
                        profile.zodiacSign.name,
                        language,
                      ),
                      style: AppTextStyles.bodySmall(
                        color: rashiOmInk,
                      ).copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '• ${profile.zodiacSign.nameHindi}',
                      style: AppTextStyles.caption(color: AppColors.mutedInk),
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

class _MenuGroup extends StatelessWidget {
  final List<Widget> children;

  const _MenuGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return CreamCard(
      padding: EdgeInsets.zero,
      radius: 20,
      child: Column(children: children),
    );
  }
}

class _EditField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;

  const _EditField({
    required this.controller,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: AppTextStyles.bodySmall(color: rashiOmInk),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.gold),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.72),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.gold),
        ),
      ),
    );
  }
}

class _EditActionRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;

  const _EditActionRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.background.withValues(alpha: 0.38),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.gold, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.bodySmall(color: AppColors.onBackground),
              ),
            ),
            Text(
              value,
              style: AppTextStyles.caption(color: AppColors.mutedInk),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;
  final bool danger;

  const _MenuRow({
    required this.icon,
    required this.title,
    required this.value,
    this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Icon(
              icon,
              color: danger ? AppColors.rose : AppColors.subtitle,
              size: 18,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.bodySmall(
                  color: danger ? AppColors.rose : AppColors.onBackground,
                ),
              ),
            ),
            if (value.isNotEmpty)
              Text(
                value,
                style: AppTextStyles.caption(color: AppColors.subtitle),
              ),
            if (onTap != null) ...[
              const SizedBox(width: 6),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.mutedInk,
                size: 17,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
