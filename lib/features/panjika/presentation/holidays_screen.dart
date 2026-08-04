import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/panjika_colors.dart';
import '../../../core/theme/panjika_fonts.dart';
import '../../../core/widgets/panjika_list_widgets.dart';
import '../../panchang/providers/panchang_providers.dart';
import '../../profile/providers/profile_providers.dart';
import '../data/models/panjika_event_item.dart';
import '../providers/panjika_providers.dart';

class HolidaysScreen extends ConsumerStatefulWidget {
  const HolidaysScreen({super.key});

  @override
  ConsumerState<HolidaysScreen> createState() => _HolidaysScreenState();
}

class _HolidaysScreenState extends ConsumerState<HolidaysScreen> {
  HolidayRegion _region = HolidayRegion.india;

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(profileProvider).language;
    final panchang = ref.watch(todaysPanchangFallbackProvider);
    final holidaysAsync = ref.watch(holidayListProvider);

    return PanjikaListScaffold(
      title: AppLocalizations.tr('Government holidays', language),
      language: language,
      todayPanchang: panchang,
      child: holidaysAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: PanjikaColors.purple),
        ),
        error: (_, _) => Center(
          child: Text(
            AppLocalizations.tr('Could not load events right now', language),
          ),
        ),
        data: (groups) {
          final items = groups[_region] ?? const [];
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    _RegionTab(
                      language: language,
                      label: AppLocalizations.tr(
                        'Government of India',
                        language,
                      ),
                      selected: _region == HolidayRegion.india,
                      onTap: () =>
                          setState(() => _region = HolidayRegion.india),
                    ),
                    const SizedBox(width: 8),
                    _RegionTab(
                      language: language,
                      label: AppLocalizations.tr('West Bengal', language),
                      selected: _region == HolidayRegion.westBengal,
                      onTap: () =>
                          setState(() => _region = HolidayRegion.westBengal),
                    ),
                    const SizedBox(width: 8),
                    _RegionTab(
                      language: language,
                      label: AppLocalizations.tr('Tripura', language),
                      selected: _region == HolidayRegion.tripura,
                      onTap: () =>
                          setState(() => _region = HolidayRegion.tripura),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PanjikaListBody(items: items, language: language),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RegionTab extends StatelessWidget {
  final String language;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RegionTab({
    required this.language,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? PanjikaColors.purple : Colors.white,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: selected
                    ? PanjikaColors.purple
                    : PanjikaColors.muted.withValues(alpha: .35),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PanjikaFonts.forLanguage(
                language,
                size: 10,
                weight: FontWeight.w700,
                color: selected ? Colors.white : PanjikaColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
