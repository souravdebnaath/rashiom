import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/panjika_colors.dart';
import '../../../core/theme/panjika_fonts.dart';
import '../../../core/utils/bengali_format.dart';
import '../../home/presentation/widgets/rashiom_native_ad.dart';
import '../../profile/providers/profile_providers.dart';
import '../data/age_calculator_service.dart';
import '../data/models/panjika_event_item.dart';
import '../providers/panjika_providers.dart';

class AgeCalculatorScreen extends ConsumerStatefulWidget {
  const AgeCalculatorScreen({super.key});

  @override
  ConsumerState<AgeCalculatorScreen> createState() =>
      _AgeCalculatorScreenState();
}

class _AgeCalculatorScreenState extends ConsumerState<AgeCalculatorScreen> {
  final _nameController = TextEditingController();
  final _scrollController = ScrollController();
  DateTime? _birthDate;
  DateTime _compareDate = DateTime.now();
  AgeBreakdown? _result;
  String? _formError;
  bool _showForm = false;

  @override
  void dispose() {
    _nameController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _digits(String value, String language) {
    if (language == 'bn') return BengaliFormat.toBnDigits(value);
    return value;
  }

  Future<void> _pickDate({required bool birth}) async {
    final language = ref.read(profileProvider).language;
    final initial = birth
        ? (_birthDate ?? DateTime(1999, 7, 17))
        : _compareDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      helpText: AppLocalizations.tr(
        birth ? 'Date of birth' : 'Compare date',
        language,
      ),
    );
    if (picked == null) return;
    setState(() {
      _formError = null;
      if (birth) {
        _birthDate = picked;
      } else {
        _compareDate = picked;
      }
    });
  }

  void _calculate() {
    final birth = _birthDate;
    if (birth == null) return;
    setState(() {
      _result = AgeCalculatorService.instance.calculate(
        birthDate: birth,
        onDate: _compareDate,
      );
      _showForm = false;
    });
  }

  Future<void> _saveProfile() async {
    final language = ref.read(profileProvider).language;
    final name = _nameController.text.trim();
    final birth = _birthDate;
    if (name.isEmpty) {
      _showValidationError(
        AppLocalizations.tr('Please enter your full name.', language),
      );
      return;
    }
    if (birth == null) {
      _showValidationError(
        AppLocalizations.tr('Please choose your date of birth.', language),
      );
      return;
    }
    setState(() => _formError = null);
    await ref
        .read(ageProfilesProvider.notifier)
        .add(AgeProfile(name: name, birthDate: birth));
    _calculate();
  }

  void _showValidationError(String message) {
    setState(() {
      _showForm = true;
      _formError = message;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: PanjikaColors.purpleDeep,
        ),
      );
  }

  void _goBack() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    context.go('/');
  }

  void _showAddForm() {
    setState(() => _showForm = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(profileProvider).language;
    final profiles = ref.watch(ageProfilesProvider);

    return Scaffold(
      backgroundColor: PanjikaColors.pageBg,
      body: Column(
        children: [
          _AgeHeader(language: language, onBack: _goBack, onAdd: _showAddForm),
          Expanded(
            child: ColoredBox(
              color: PanjikaColors.white,
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
                children: [
                  if (_showForm) ...[
                    const SizedBox(height: 12),
                    _FormCard(
                      language: language,
                      nameController: _nameController,
                      birthDate: _birthDate,
                      compareDate: _compareDate,
                      errorText: _formError,
                      onNameChanged: (_) {
                        if (_formError != null) {
                          setState(() => _formError = null);
                        }
                      },
                      onPickBirth: () => _pickDate(birth: true),
                      onPickCompare: () => _pickDate(birth: false),
                      onSubmit: _saveProfile,
                    ),
                  ],
                  if (profiles.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ...profiles.map((profile) {
                      final breakdown = AgeCalculatorService.instance.calculate(
                        birthDate: profile.birthDate,
                        onDate: _compareDate,
                      );
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _ProfileCard(
                          language: language,
                          name: profile.name,
                          breakdown: breakdown,
                          onTap: () {
                            setState(() {
                              _birthDate = profile.birthDate;
                              _result = breakdown;
                            });
                          },
                        ),
                      );
                    }),
                  ],
                  if (_result != null) ...[
                    const SizedBox(height: 8),
                    _ResultCard(
                      language: language,
                      breakdown: _result!,
                      digits: _digits,
                    ),
                  ],
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
          const ColoredBox(
            color: Color(0xFFF1F1F4),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              child: RashiOmAdaptiveBannerAd(
                placement: 'age_calculator_sticky_bottom',
                backgroundColor: Color(0xFFF1F1F4),
                useStandardBanner: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AgeHeader extends StatelessWidget {
  final String language;
  final VoidCallback onBack;
  final VoidCallback onAdd;

  const _AgeHeader({
    required this.language,
    required this.onBack,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: PanjikaColors.headerGradient),
      padding: EdgeInsets.fromLTRB(4, topInset + 6, 14, 18),
      child: Column(
        children: [
          SizedBox(
            height: 48,
            child: Row(
              children: [
                IconButton(
                  onPressed: onBack,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
                  ),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                Expanded(
                  child: Text(
                    AppLocalizations.tr('Age Calculator', language),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PanjikaFonts.forLanguage(
                      language,
                      size: 18,
                      weight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onAdd,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: .14),
                  ),
                  icon: const Icon(Icons.add_rounded, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .13),
                  border: Border.all(
                    color: PanjikaColors.gold.withValues(alpha: .38),
                  ),
                ),
                child: const Icon(
                  Icons.cake_rounded,
                  color: PanjikaColors.gold,
                  size: 31,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.tr('Current age', language),
                      style: PanjikaFonts.forLanguage(
                        language,
                        size: 13,
                        weight: FontWeight.w800,
                        color: PanjikaColors.gold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      AppLocalizations.tr('Add profile', language),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PanjikaFonts.forLanguage(
                        language,
                        size: 28,
                        weight: FontWeight.w900,
                        color: Colors.white,
                      ),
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

class _FormCard extends StatelessWidget {
  final String language;
  final TextEditingController nameController;
  final DateTime? birthDate;
  final DateTime compareDate;
  final String? errorText;
  final ValueChanged<String> onNameChanged;
  final VoidCallback onPickBirth;
  final VoidCallback onPickCompare;
  final VoidCallback onSubmit;

  const _FormCard({
    required this.language,
    required this.nameController,
    required this.birthDate,
    required this.compareDate,
    required this.errorText,
    required this.onNameChanged,
    required this.onPickBirth,
    required this.onPickCompare,
    required this.onSubmit,
  });

  String _formatDate(DateTime? date) {
    if (date == null) return 'DD-MM-YYYY';
    return DateFormat('dd-MM-yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE9F0),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.tr('Enter name and age', language),
            style: PanjikaFonts.forLanguage(
              language,
              size: 16,
              weight: FontWeight.w800,
              color: PanjikaColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: nameController,
            onChanged: onNameChanged,
            decoration: InputDecoration(
              labelText: AppLocalizations.tr('Name', language),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          if (errorText != null) ...[
            const SizedBox(height: 10),
            _ValidationMessage(text: errorText!),
          ],
          const SizedBox(height: 10),
          _DateTile(
            label: AppLocalizations.tr('Date of birth', language),
            value: _formatDate(birthDate),
            onTap: onPickBirth,
          ),
          const SizedBox(height: 10),
          _DateTile(
            label: AppLocalizations.tr('Compare date', language),
            value: _formatDate(compareDate),
            onTap: onPickCompare,
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: PanjikaColors.purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: Text(
                AppLocalizations.tr('See age', language),
                style: PanjikaFonts.forLanguage(
                  language,
                  size: 15,
                  weight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DateTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                color: PanjikaColors.purple,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: const TextStyle(fontSize: 11)),
                    Text(
                      value,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ValidationMessage extends StatelessWidget {
  final String text;

  const _ValidationMessage({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3F0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE45A45).withValues(alpha: .35),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Color(0xFFE45A45),
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Color(0xFF9D2D21),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final String language;
  final String name;
  final AgeBreakdown breakdown;
  final VoidCallback onTap;

  const _ProfileCard({
    required this.language,
    required this.name,
    required this.breakdown,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ageLine = language == 'bn'
        ? '${BengaliFormat.toBnDigitsInt(breakdown.years)} ${AppLocalizations.tr('years', language)} ${BengaliFormat.toBnDigitsInt(breakdown.months)} ${AppLocalizations.tr('months', language)} ${BengaliFormat.toBnDigitsInt(breakdown.days)} ${AppLocalizations.tr('days', language)}'
        : '${breakdown.years} ${AppLocalizations.tr('years', language)} ${breakdown.months} ${AppLocalizations.tr('months', language)} ${breakdown.days} ${AppLocalizations.tr('days', language)}';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: PanjikaFonts.forLanguage(
                  language,
                  size: 16,
                  weight: FontWeight.w800,
                  color: PanjikaColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.tr('Current age', language),
                style: TextStyle(color: PanjikaColors.muted),
              ),
              Text(
                ageLine,
                style: PanjikaFonts.forLanguage(
                  language,
                  size: 24,
                  weight: FontWeight.w800,
                  color: PanjikaColors.purple,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String language;
  final AgeBreakdown breakdown;
  final String Function(String, String) digits;

  const _ResultCard({
    required this.language,
    required this.breakdown,
    required this.digits,
  });

  @override
  Widget build(BuildContext context) {
    final yearLabel = AppLocalizations.tr('years', language);
    final monthLabel = AppLocalizations.tr('months', language);
    final dayLabel = AppLocalizations.tr('days', language);
    final totalItems = [
      _AgeStatData(
        icon: Icons.calendar_view_week_rounded,
        label: AppLocalizations.tr('weeks', language),
        value: digits('${breakdown.weeks}', language),
        suffix: digits('${breakdown.weekDays} $dayLabel', language),
      ),
      _AgeStatData(
        icon: Icons.today_rounded,
        label: AppLocalizations.tr('days', language),
        value: digits('${breakdown.totalDays}', language),
      ),
      _AgeStatData(
        icon: Icons.schedule_rounded,
        label: AppLocalizations.tr('hours', language),
        value: digits('${breakdown.hours}', language),
      ),
      _AgeStatData(
        icon: Icons.timelapse_rounded,
        label: AppLocalizations.tr('minutes', language),
        value: digits('${breakdown.minutes}', language),
      ),
    ];

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
          decoration: BoxDecoration(
            gradient: PanjikaColors.headerGradient,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: PanjikaColors.purpleDeep.withValues(alpha: .18),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: .14),
                      border: Border.all(
                        color: PanjikaColors.gold.withValues(alpha: .42),
                      ),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: PanjikaColors.gold,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      AppLocalizations.tr('Current age', language),
                      style: PanjikaFonts.forLanguage(
                        language,
                        size: 17,
                        weight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _AgeHeroMetric(
                      value: digits('${breakdown.years}', language),
                      label: yearLabel,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _AgeHeroMetric(
                      value: digits('${breakdown.months}', language),
                      label: monthLabel,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _AgeHeroMetric(
                      value: digits('${breakdown.days}', language),
                      label: dayLabel,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: .16),
                  ),
                ),
                child: Text(
                  digits(
                    '${breakdown.totalDays} $dayLabel • ${breakdown.hours} ${AppLocalizations.tr('hours', language)}',
                    language,
                  ),
                  textAlign: TextAlign.center,
                  style: PanjikaFonts.forLanguage(
                    language,
                    size: 13,
                    weight: FontWeight.w800,
                    color: PanjikaColors.gold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: PanjikaColors.gold.withValues(alpha: .18),
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = (constraints.maxWidth - 8) / 2;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final item in totalItems)
                    SizedBox(
                      width: itemWidth,
                      child: _AgeStatTile(item: item, language: language),
                    ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7E5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: PanjikaColors.gold.withValues(alpha: .32),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: PanjikaColors.gold.withValues(alpha: .20),
                ),
                child: const Icon(
                  Icons.celebration_rounded,
                  color: PanjikaColors.purple,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.tr('Next birthday', language),
                      style: PanjikaFonts.forLanguage(
                        language,
                        size: 13,
                        weight: FontWeight.w800,
                        color: PanjikaColors.muted,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      digits(
                        '${breakdown.nextBirthdayMonths} $monthLabel ${breakdown.nextBirthdayDays} $dayLabel',
                        language,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PanjikaFonts.forLanguage(
                        language,
                        size: 22,
                        weight: FontWeight.w900,
                        color: PanjikaColors.purple,
                      ),
                    ),
                    if (breakdown.nextBirthdayWeekday.isNotEmpty)
                      Text(
                        breakdown.nextBirthdayWeekday,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PanjikaFonts.forLanguage(
                          language,
                          size: 12,
                          weight: FontWeight.w700,
                          color: PanjikaColors.ink.withValues(alpha: .68),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AgeHeroMetric extends StatelessWidget {
  final String value;
  final String label;

  const _AgeHeroMetric({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .13),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: .16)),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: PanjikaFonts.forLanguage(
                'en',
                size: 28,
                weight: FontWeight.w900,
                color: PanjikaColors.gold,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PanjikaFonts.forLanguage(
              'en',
              size: 12,
              weight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _AgeStatData {
  final IconData icon;
  final String label;
  final String value;
  final String? suffix;

  const _AgeStatData({
    required this.icon,
    required this.label,
    required this.value,
    this.suffix,
  });
}

class _AgeStatTile extends StatelessWidget {
  final _AgeStatData item;
  final String language;

  const _AgeStatTile({required this.item, required this.language});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PanjikaColors.pageBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(item.icon, color: PanjikaColors.purple, size: 20),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PanjikaFonts.forLanguage(
                    language,
                    size: 11,
                    weight: FontWeight.w800,
                    color: PanjikaColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.suffix == null
                      ? item.value
                      : '${item.value} + ${item.suffix}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PanjikaFonts.forLanguage(
                    language,
                    size: 15,
                    weight: FontWeight.w900,
                    color: PanjikaColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
