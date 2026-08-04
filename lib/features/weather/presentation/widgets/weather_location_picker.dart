import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/services/open_meteo_weather_service.dart';
import '../../../../core/theme/panjika_colors.dart';
import '../../../../core/theme/panjika_fonts.dart';
import '../../providers/weather_providers.dart';

Future<void> showWeatherLocationPicker({
  required BuildContext context,
  required WidgetRef ref,
  required String language,
  required String profilePlace,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: _WeatherLocationPickerSheet(
          language: language,
          profilePlace: profilePlace,
        ),
      );
    },
  );
}

class _WeatherLocationPickerSheet extends ConsumerStatefulWidget {
  final String language;
  final String profilePlace;

  const _WeatherLocationPickerSheet({
    required this.language,
    required this.profilePlace,
  });

  @override
  ConsumerState<_WeatherLocationPickerSheet> createState() =>
      _WeatherLocationPickerSheetState();
}

class _WeatherLocationPickerSheetState
    extends ConsumerState<_WeatherLocationPickerSheet> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _query = value.trim());
    });
  }

  Future<void> _pick(WeatherLocation location) async {
    await ref.read(weatherLocationControllerProvider.notifier).select(location);
    ref.invalidate(weatherForecastProvider);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final language = widget.language;
    final searchAsync = _query.length >= 2
        ? ref.watch(weatherLocationSearchProvider(_query))
        : const AsyncValue<List<GeocodingSearchResult>>.data([]);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              AppLocalizations.tr('Change location', language),
              style: PanjikaFonts.forLanguage(
                language,
                size: 18,
                weight: FontWeight.w800,
                color: PanjikaColors.ink,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              onChanged: _onQueryChanged,
              decoration: InputDecoration(
                hintText: AppLocalizations.tr('Search city or area', language),
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: PanjikaColors.pageBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await ref
                          .read(weatherLocationControllerProvider.notifier)
                          .useDeviceLocation();
                      ref.invalidate(weatherForecastProvider);
                      if (context.mounted) Navigator.pop(context);
                    },
                    icon: const Icon(Icons.my_location_rounded, size: 18),
                    label: Text(
                      AppLocalizations.tr('Use current location', language),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await ref
                          .read(weatherLocationControllerProvider.notifier)
                          .useProfilePlace(widget.profilePlace);
                      ref.invalidate(weatherForecastProvider);
                      if (context.mounted) Navigator.pop(context);
                    },
                    icon: const Icon(Icons.home_work_outlined, size: 18),
                    label: Text(
                      AppLocalizations.tr('Profile city', language),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.38,
              ),
              child: searchAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(color: PanjikaColors.purple),
                  ),
                ),
                error: (_, _) => Text(
                  AppLocalizations.tr(
                    'Could not search locations right now',
                    language,
                  ),
                ),
                data: (results) {
                  if (_query.length < 2) {
                    return Text(
                      AppLocalizations.tr(
                        'Type at least 2 letters to search',
                        language,
                      ),
                      style: TextStyle(color: PanjikaColors.muted),
                    );
                  }
                  if (results.isEmpty) {
                    return Text(
                      AppLocalizations.tr('No locations found', language),
                      style: TextStyle(color: PanjikaColors.muted),
                    );
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = results[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.location_city_outlined),
                        title: Text(
                          item.name,
                          style: PanjikaFonts.forLanguage(
                            language,
                            size: 15,
                            weight: FontWeight.w700,
                            color: PanjikaColors.ink,
                          ),
                        ),
                        subtitle: item.subtitle.isEmpty
                            ? null
                            : Text(item.subtitle),
                        onTap: () => _pick(item.toWeatherLocation()),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
