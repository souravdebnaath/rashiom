import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/services/open_meteo_weather_service.dart';
import '../../../core/theme/panjika_colors.dart';
import '../../../core/theme/panjika_fonts.dart';
import '../../horoscope/data/zodiac_signs.dart';
import '../../home/presentation/widgets/rashiom_native_ad.dart';
import '../../profile/data/models/user_profile.dart';
import '../../profile/providers/profile_providers.dart';
import '../../weather/providers/weather_providers.dart';
import 'daily_horoscope_screen.dart';

class HoroscopeGateScreen extends ConsumerWidget {
  const HoroscopeGateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    if (profile.needsHoroscopeSetup) {
      return HoroscopeSetupScreen(onComplete: () => context.go('/horoscope'));
    }
    return const DailyHoroscopeScreen();
  }
}

extension HoroscopeProfileGate on UserProfile {
  bool get needsHoroscopeSetup =>
      name.trim().isEmpty ||
      gender.trim().isEmpty ||
      (placeOfBirth ?? '').trim().isEmpty;
}

class HoroscopeSetupScreen extends ConsumerStatefulWidget {
  final VoidCallback? onComplete;

  const HoroscopeSetupScreen({super.key, this.onComplete});

  @override
  ConsumerState<HoroscopeSetupScreen> createState() =>
      _HoroscopeSetupScreenState();
}

class _HoroscopeSetupScreenState extends ConsumerState<HoroscopeSetupScreen> {
  final _nameController = TextEditingController();
  final _placeController = TextEditingController();
  Timer? _locationDebounce;
  DateTime _dob = DateTime(1999, 7, 17);
  TimeOfDay? _time = const TimeOfDay(hour: 6, minute: 0);
  bool _timeUnknown = false;
  String _gender = 'Male';
  String _signName = 'Aries';
  bool _rashiUnknown = false;
  bool _saving = false;
  int _step = 0;
  String _locationQuery = '';

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileProvider);
    _nameController.text = profile.name;
    _placeController.text = profile.placeOfBirth ?? 'Kolkata, West Bengal';
    _dob = profile.dateOfBirth;
    _time = profile.timeOfBirth ?? const TimeOfDay(hour: 6, minute: 0);
    _timeUnknown = false;
    _gender = profile.gender.isEmpty ? 'Male' : profile.gender;
    _signName = profile.zodiacSign.name;
    _rashiUnknown = false;
  }

  @override
  void dispose() {
    _locationDebounce?.cancel();
    _nameController.dispose();
    _placeController.dispose();
    super.dispose();
  }

  void _onPlaceChanged(String value) {
    _locationDebounce?.cancel();
    _locationDebounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _locationQuery = value.trim());
    });
  }

  void _selectPlace(GeocodingSearchResult item) {
    final label = _locationLabel(item);
    _locationDebounce?.cancel();
    _placeController.text = label;
    setState(() => _locationQuery = '');
    FocusScope.of(context).unfocus();
  }

  String _locationLabel(GeocodingSearchResult item) {
    final parts = [item.name, item.adminArea, item.country]
        .whereType<String>()
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toSet()
        .toList();
    return parts.join(', ');
  }

  void _nextStep(String language) {
    if (_nameController.text.trim().isEmpty) {
      _showMessage(AppLocalizations.tr('Name', language));
      return;
    }
    setState(() => _step = 1);
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob,
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _dob = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 6, minute: 0),
    );
    if (picked != null) {
      setState(() {
        _time = picked;
        _timeUnknown = false;
      });
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final language = ref.read(profileProvider).language;
    if (_placeController.text.trim().isEmpty) {
      _showMessage(AppLocalizations.tr('Please select birth place.', language));
      return;
    }
    setState(() => _saving = true);
    await ref
        .read(profileProvider.notifier)
        .updateProfile(
          name: _nameController.text.trim(),
          gender: _gender,
          dateOfBirth: _dob,
          timeOfBirth: _timeUnknown ? null : _time,
          birthTimeUnknown: _timeUnknown,
          placeOfBirth: _placeController.text.trim(),
        );
    if (mounted) {
      setState(() => _saving = false);
      if (widget.onComplete != null) {
        widget.onComplete!();
      } else {
        Navigator.maybePop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(profileProvider).language;
    final searchAsync = _locationQuery.length >= 2
        ? ref.watch(weatherLocationSearchProvider(_locationQuery))
        : const AsyncValue<List<GeocodingSearchResult>>.data([]);

    return Scaffold(
      backgroundColor: PanjikaColors.pageBg,
      extendBodyBehindAppBar: true,
      bottomNavigationBar: _setupBannerAd(
        _step == 0 ? 'rashifal_setup_personal' : 'rashifal_setup_birth',
      ),
      body: Column(
        children: [
          _setupHeader(language),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: _step == 0
                  ? _identityStep(language)
                  : _birthStep(language, searchAsync),
            ),
          ),
        ],
      ),
    );
  }

  Widget _setupHeader(String language) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        12,
        MediaQuery.paddingOf(context).top + 4,
        12,
        12,
      ),
      decoration: const BoxDecoration(
        gradient: PanjikaColors.headerGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: _step == 0
                    ? () => Navigator.maybePop(context)
                    : () => setState(() => _step = 0),
                icon: Icon(
                  _step == 0
                      ? Icons.arrow_back_ios_new_rounded
                      : Icons.arrow_back_rounded,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: .20),
                  ),
                ),
                child: Text(
                  '${_step + 1}/2',
                  style: PanjikaFonts.forLanguage(
                    language,
                    size: 12,
                    weight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              _step == 0
                  ? AppLocalizations.tr('Your details', language)
                  : AppLocalizations.tr('Birth details', language),
              style: PanjikaFonts.forLanguage(
                language,
                size: 21,
                weight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              AppLocalizations.tr(
                'Enter your details for personalised rashifal',
                language,
              ),
              style: PanjikaFonts.forLanguage(
                language,
                size: 12,
                weight: FontWeight.w600,
                color: Colors.white.withValues(alpha: .74),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _identityStep(String language) {
    return ListView(
      key: const ValueKey('identity_step'),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 82),
      children: [
        _stepDots(),
        const SizedBox(height: 8),
        _setupCard(
          language: language,
          title: AppLocalizations.tr('Personal', language),
          icon: Icons.person_outline_rounded,
          children: [
            _field(
              label: AppLocalizations.tr('Name', language),
              child: TextField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: _inputDecoration(
                  AppLocalizations.tr('Name', language),
                  Icons.badge_outlined,
                ),
              ),
            ),
            _field(
              label: AppLocalizations.tr('Gender', language),
              child: DropdownButtonFormField<String>(
                initialValue: _gender,
                decoration: _inputDecoration(
                  AppLocalizations.tr('Gender', language),
                  Icons.wc_rounded,
                ),
                items: ['Male', 'Female', 'Other']
                    .map(
                      (g) => DropdownMenuItem(
                        value: g,
                        child: Text(AppLocalizations.tr(g, language)),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _gender = value ?? 'Male'),
              ),
            ),
            _field(
              label: AppLocalizations.tr('Rashi', language),
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _signName,
                    decoration: _inputDecoration(
                      AppLocalizations.tr('Rashi', language),
                    ),
                    items: zodiacSigns
                        .map(
                          (sign) => DropdownMenuItem(
                            value: sign.name,
                            child: _rashiDropdownItem(
                              language: language,
                              assetPath: sign.iconAsset,
                              label: AppLocalizations.zodiac(
                                sign.name,
                                language,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    selectedItemBuilder: (context) => zodiacSigns
                        .map(
                          (sign) => _rashiDropdownItem(
                            language: language,
                            assetPath: sign.iconAsset,
                            label: AppLocalizations.zodiac(sign.name, language),
                            compact: true,
                          ),
                        )
                        .toList(),
                    onChanged: _rashiUnknown
                        ? null
                        : (value) =>
                              setState(() => _signName = value ?? 'Aries'),
                  ),
                  const SizedBox(height: 8),
                  _unknownRashiTile(language),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _primaryButton(
          language: language,
          label: AppLocalizations.tr('Next', language),
          icon: Icons.arrow_forward_rounded,
          onPressed: () => _nextStep(language),
        ),
      ],
    );
  }

  Widget _unknownRashiTile(String language) {
    return Material(
      color: _rashiUnknown
          ? PanjikaColors.cream
          : PanjikaColors.pageBg.withValues(alpha: .65),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _rashiUnknown = !_rashiUnknown),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _rashiUnknown
                  ? PanjikaColors.purple.withValues(alpha: .28)
                  : Colors.black.withValues(alpha: .04),
            ),
          ),
          child: Row(
            children: [
              Icon(
                _rashiUnknown
                    ? Icons.check_circle_rounded
                    : Icons.help_outline_rounded,
                size: 18,
                color: _rashiUnknown
                    ? PanjikaColors.purple
                    : PanjikaColors.muted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppLocalizations.tr('I don\'t know my Rashi', language),
                  style: PanjikaFonts.forLanguage(
                    language,
                    size: 12,
                    weight: FontWeight.w800,
                    color: PanjikaColors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rashiDropdownItem({
    required String language,
    required String assetPath,
    required String label,
    bool compact = false,
  }) {
    final imageSize = compact ? 24.0 : 28.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipOval(
          child: Image.asset(
            assetPath,
            width: imageSize,
            height: imageSize,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              width: imageSize,
              height: imageSize,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: PanjikaColors.cream,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                size: 15,
                color: PanjikaColors.purple,
              ),
            ),
          ),
        ),
        const SizedBox(width: 9),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PanjikaFonts.forLanguage(
              language,
              size: compact ? 13 : 14,
              weight: FontWeight.w800,
              color: PanjikaColors.ink,
            ),
          ),
        ),
      ],
    );
  }

  Widget _birthStep(
    String language,
    AsyncValue<List<GeocodingSearchResult>> searchAsync,
  ) {
    return ListView(
      key: const ValueKey('birth_step'),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 82),
      children: [
        _stepDots(),
        const SizedBox(height: 8),
        _setupCard(
          language: language,
          title: AppLocalizations.tr('Birth details', language),
          icon: Icons.cake_outlined,
          children: [
            _field(
              label: AppLocalizations.tr('Date of Birth', language),
              child: _tapField(
                language: language,
                icon: Icons.calendar_month_rounded,
                text: '${_dob.day}/${_dob.month}/${_dob.year}',
                onTap: _pickDate,
              ),
            ),
            _field(
              label: AppLocalizations.tr('Birth Time', language),
              child: Row(
                children: [
                  Expanded(
                    child: _tapField(
                      language: language,
                      icon: Icons.schedule_rounded,
                      text: _timeUnknown || _time == null
                          ? AppLocalizations.tr('Unknown', language)
                          : '${_time!.hour.toString().padLeft(2, '0')}:${_time!.minute.toString().padLeft(2, '0')}',
                      onTap: _timeUnknown ? null : _pickTime,
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    selected: _timeUnknown,
                    label: Text(
                      AppLocalizations.tr('Unknown', language),
                      style: PanjikaFonts.forLanguage(
                        language,
                        size: 12,
                        weight: FontWeight.w700,
                      ),
                    ),
                    avatar: Icon(
                      _timeUnknown
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 16,
                    ),
                    onSelected: (value) {
                      setState(() {
                        _timeUnknown = value;
                        if (!value && _time == null) {
                          _time = const TimeOfDay(hour: 6, minute: 0);
                        }
                      });
                    },
                    selectedColor: PanjikaColors.cream,
                    checkmarkColor: PanjikaColors.purple,
                  ),
                ],
              ),
            ),
            _field(
              label: AppLocalizations.tr('Birth Place', language),
              child: Column(
                children: [
                  TextField(
                    controller: _placeController,
                    onChanged: _onPlaceChanged,
                    decoration: _inputDecoration(
                      AppLocalizations.tr('Search city or place', language),
                      Icons.search_rounded,
                    ),
                  ),
                  _locationResults(language, searchAsync),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _secondaryButton(
                language: language,
                label: AppLocalizations.tr('Go back', language),
                icon: Icons.arrow_back_rounded,
                onPressed: () => setState(() => _step = 0),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _primaryButton(
                language: language,
                label: _saving
                    ? '...'
                    : AppLocalizations.tr('See my rashifal', language),
                icon: Icons.auto_awesome_rounded,
                onPressed: _saving ? null : _save,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _setupBannerAd(String placement) {
    return Material(
      color: Colors.transparent,
      elevation: 10,
      shadowColor: Colors.black.withValues(alpha: .12),
      child: Container(
        color: PanjikaColors.pageBg,
        padding: const EdgeInsets.fromLTRB(10, 4, 10, 6),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: RashiOmAdaptiveBannerAd(
            key: ValueKey(placement),
            placement: placement,
            backgroundColor: PanjikaColors.pageBg,
            useStandardBanner: true,
          ),
        ),
      ),
    );
  }

  Widget _field({required String label, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: PanjikaColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }

  Widget _setupCard({
    required String language,
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .07),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: PanjikaColors.cream,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: PanjikaColors.purple, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: PanjikaFonts.forLanguage(
                    language,
                    size: 16,
                    weight: FontWeight.w900,
                    color: PanjikaColors.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ...children,
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, [IconData? icon]) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon, size: 20),
      filled: true,
      fillColor: PanjikaColors.pageBg,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.black.withValues(alpha: .04)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: PanjikaColors.purple, width: 1.2),
      ),
    );
  }

  Widget _tapField({
    required String language,
    required IconData icon,
    required String text,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: onTap == null
          ? PanjikaColors.pageBg.withValues(alpha: .55)
          : PanjikaColors.pageBg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 42),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.black.withValues(alpha: .04)),
          ),
          child: Row(
            children: [
              Icon(icon, color: PanjikaColors.muted, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PanjikaFonts.forLanguage(
                    language,
                    size: 13,
                    weight: FontWeight.w700,
                    color: onTap == null
                        ? PanjikaColors.muted
                        : PanjikaColors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _locationResults(
    String language,
    AsyncValue<List<GeocodingSearchResult>> searchAsync,
  ) {
    if (_locationQuery.isEmpty) {
      return const SizedBox.shrink();
    }

    if (_locationQuery.length < 2) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            AppLocalizations.tr('Type at least 2 letters to search', language),
            style: PanjikaFonts.forLanguage(
              language,
              size: 12,
              weight: FontWeight.w600,
              color: PanjikaColors.muted,
            ),
          ),
        ),
      );
    }

    return searchAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.only(top: 12),
        child: SizedBox(
          height: 2,
          child: LinearProgressIndicator(
            color: PanjikaColors.purple,
            backgroundColor: PanjikaColors.cream,
          ),
        ),
      ),
      error: (_, _) => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Text(
          AppLocalizations.tr('Could not search locations right now', language),
          style: const TextStyle(color: PanjikaColors.muted),
        ),
      ),
      data: (results) {
        if (results.isEmpty) {
          return Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              AppLocalizations.tr('No locations found', language),
              style: const TextStyle(color: PanjikaColors.muted),
            ),
          );
        }
        return Container(
          margin: const EdgeInsets.only(top: 8),
          constraints: const BoxConstraints(maxHeight: 174),
          decoration: BoxDecoration(
            color: PanjikaColors.pageBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.black.withValues(alpha: .05)),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 4),
            itemCount: results.length.clamp(0, 6),
            separatorBuilder: (_, _) =>
                Divider(height: 1, color: Colors.black.withValues(alpha: .06)),
            itemBuilder: (context, index) {
              final item = results[index];
              return ListTile(
                dense: true,
                visualDensity: VisualDensity.compact,
                leading: const Icon(
                  Icons.location_city_outlined,
                  color: PanjikaColors.purple,
                ),
                title: Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PanjikaFonts.forLanguage(
                    language,
                    size: 14,
                    weight: FontWeight.w800,
                    color: PanjikaColors.ink,
                  ),
                ),
                subtitle: item.subtitle.isEmpty
                    ? null
                    : Text(
                        item.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                onTap: () => _selectPlace(item),
              );
            },
          ),
        );
      },
    );
  }

  Widget _stepDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(2, (index) {
        final active = index == _step;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: active ? 28 : 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: active ? PanjikaColors.purple : Colors.black12,
            borderRadius: BorderRadius.circular(99),
          ),
        );
      }),
    );
  }

  Widget _primaryButton({
    required String language,
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      height: 44,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: PanjikaColors.purple,
          foregroundColor: Colors.white,
          disabledBackgroundColor: PanjikaColors.purple.withValues(alpha: .55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        icon: Icon(icon, size: 18),
        label: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: PanjikaFonts.forLanguage(
            language,
            size: 13,
            weight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _secondaryButton({
    required String language,
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      height: 44,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: PanjikaColors.purple,
          side: BorderSide(color: PanjikaColors.purple.withValues(alpha: .28)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: Icon(icon, size: 18),
        label: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: PanjikaFonts.forLanguage(
            language,
            size: 13,
            weight: FontWeight.w900,
            color: PanjikaColors.purple,
          ),
        ),
      ),
    );
  }
}
