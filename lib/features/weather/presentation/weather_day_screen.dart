import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/services/open_meteo_weather_service.dart';
import '../../../core/theme/panjika_colors.dart';
import '../../../core/theme/panjika_fonts.dart';
import '../../../core/utils/bengali_format.dart';
import '../../home/presentation/widgets/rashiom_native_ad.dart';
import '../../profile/providers/profile_providers.dart';
import '../providers/weather_providers.dart';
import 'widgets/weather_condition_icon.dart';

class WeatherDayScreen extends ConsumerWidget {
  final int dayIndex;

  const WeatherDayScreen({super.key, required this.dayIndex});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(profileProvider).language;
    final forecastAsync = ref.watch(weatherForecastProvider);

    return Scaffold(
      backgroundColor: PanjikaColors.pageBg,
      body: forecastAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: PanjikaColors.purple),
        ),
        error: (_, _) => Center(
          child: Text(
            AppLocalizations.tr(
              'Weather data is not available right now',
              language,
            ),
          ),
        ),
        data: (forecast) {
          if (dayIndex < 0 || dayIndex >= forecast.daily.length) {
            return Center(
              child: Text(
                AppLocalizations.tr(
                  'Weather data is not available right now',
                  language,
                ),
              ),
            );
          }

          final day = forecast.daily[dayIndex];
          final dayHourly = forecast.hourly.where((point) {
            return point.time.year == day.date.year &&
                point.time.month == day.date.month &&
                point.time.day == day.date.day;
          }).toList();

          return _WeatherDayBody(
            forecast: forecast,
            day: day,
            dayHourly: dayHourly,
            language: language,
            profilePlace: ref.watch(profileProvider).placeOfBirth,
          );
        },
      ),
    );
  }
}

void _closeWeatherDayScreen(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/weather');
  }
}

class _WeatherDayBody extends StatelessWidget {
  final WeatherForecast forecast;
  final WeatherDailyPoint day;
  final List<WeatherHourlyPoint> dayHourly;
  final String language;
  final String? profilePlace;

  const _WeatherDayBody({
    required this.forecast,
    required this.day,
    required this.dayHourly,
    required this.language,
    required this.profilePlace,
  });

  String _num(num value) {
    if (language == 'bn') return BengaliFormat.toBnDigitsInt(value.round());
    return '${value.round()}';
  }

  String _temp(num value) => '${_num(value)}°';

  String _rainLabel(int percent) {
    if (language == 'bn') return BengaliFormat.toBnDigitsInt(percent);
    return '$percent';
  }

  String _hourLabel(DateTime time) {
    var hour = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'pm' : 'am';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    final label = '${hour.toString().padLeft(2, '0')}:$minute$period';
    return language == 'bn' ? BengaliFormat.toBnDigits(label) : label;
  }

  @override
  Widget build(BuildContext context) {
    final locale = language == 'bn' ? 'bn' : (language == 'hi' ? 'hi' : 'en');
    final dayName = DateFormat('EEEE', locale).format(day.date);
    var dateLabel = DateFormat('d MMMM yyyy', locale).format(day.date);
    if (language == 'bn') dateLabel = BengaliFormat.toBnDigits(dateLabel);

    final condition = OpenMeteoWeatherService.weatherLabel(
      day.weatherCode,
      language: language,
    );

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: PanjikaColors.headerGradient,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                4,
                MediaQuery.paddingOf(context).top + 6,
                16,
                20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 48,
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => _closeWeatherDayScreen(context),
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
                            AppLocalizations.tr('7-day forecast', language),
                            style: PanjikaFonts.forLanguage(
                              language,
                              size: 18,
                              weight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                dayName,
                                style: PanjikaFonts.forLanguage(
                                  language,
                                  size: 22,
                                  weight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                dateLabel,
                                style: PanjikaFonts.forLanguage(
                                  language,
                                  size: 14,
                                  weight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: .82),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${_temp(day.maxTempC)} / ${_temp(day.minTempC)}',
                                style: PanjikaFonts.forLanguage(
                                  language,
                                  size: 34,
                                  weight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                condition,
                                style: PanjikaFonts.forLanguage(
                                  language,
                                  size: 15,
                                  weight: FontWeight.w600,
                                  color: Colors.white.withValues(alpha: .9),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            WeatherConditionIcon(
                              weatherCode: day.weatherCode,
                              isDay: true,
                              size: 88,
                            ),
                            const SizedBox(height: 8),
                            RainChanceBadge(
                              percent: day.precipitationProbability,
                              label: _rainLabel(day.precipitationProbability),
                              precipitationMm: day.precipitationSumMm,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      forecast.location.displayLabel(
                        profilePlace: profilePlace,
                        language: language,
                      ),
                      style: PanjikaFonts.forLanguage(
                        language,
                        size: 14,
                        weight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
            child: Text(
              AppLocalizations.tr('Hourly forecast', language),
              style: PanjikaFonts.forLanguage(
                language,
                size: 18,
                weight: FontWeight.w800,
                color: PanjikaColors.ink,
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 152,
            child: dayHourly.isEmpty
                ? Center(
                    child: Text(
                      AppLocalizations.tr(
                        'Weather data is not available right now',
                        language,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: dayHourly.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final point = dayHourly[index];
                      return _HourlyCard(
                        language: language,
                        temp: _temp(point.temperatureC),
                        timeLabel: _hourLabel(point.time),
                        rainLabel: _rainLabel(point.precipitationProbability),
                        point: point,
                      );
                    },
                  ),
          ),
        ),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: RashiOmNativeAd.weatherFeed(),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.tr('Daily details', language),
                  style: PanjikaFonts.forLanguage(
                    language,
                    size: 18,
                    weight: FontWeight.w800,
                    color: PanjikaColors.ink,
                  ),
                ),
                const SizedBox(height: 10),
                _InfoTile(
                  title: AppLocalizations.tr('Sunrise', language),
                  value: day.sunrise,
                ),
                _InfoTile(
                  title: AppLocalizations.tr('Sunset', language),
                  value: day.sunset,
                ),
                _InfoTile(
                  title: AppLocalizations.tr('UV Index', language),
                  value: _num(day.uvIndexMax.round()),
                ),
                _InfoTile(
                  title: AppLocalizations.tr('Wind', language),
                  value:
                      '${_num(day.windSpeedMaxKmh.round())} ${AppLocalizations.tr('km/h', language)}',
                ),
                const SizedBox(height: 12),
                const Center(
                  child: RashiOmMediumRectangleAd(
                    adUnitId: RashiOmNativeAd.weatherMediumRectangleAdUnitId,
                    placement: 'weather_day',
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HourlyCard extends StatelessWidget {
  final String language;
  final String temp;
  final String timeLabel;
  final String rainLabel;
  final WeatherHourlyPoint point;

  const _HourlyCard({
    required this.language,
    required this.temp,
    required this.timeLabel,
    required this.rainLabel,
    required this.point,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 82,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            temp,
            style: PanjikaFonts.forLanguage(
              language,
              size: 16,
              weight: FontWeight.w800,
              color: PanjikaColors.ink,
            ),
          ),
          WeatherConditionIcon(
            weatherCode: point.weatherCode,
            isDay: point.isDay,
            size: 34,
          ),
          RainChanceBadge(
            percent: point.precipitationProbability,
            label: rainLabel,
            iconSize: 20,
            compact: true,
          ),
          Text(
            timeLabel,
            style: PanjikaFonts.forLanguage(
              language,
              size: 11,
              weight: FontWeight.w500,
              color: PanjikaColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String title;
  final String value;

  const _InfoTile({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: PanjikaColors.ink,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1565C0),
            ),
          ),
        ],
      ),
    );
  }
}
