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
import 'widgets/weather_location_picker.dart';

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(profileProvider).language;
    final forecastAsync = ref.watch(weatherForecastProvider);

    return Scaffold(
      backgroundColor: PanjikaColors.pageBg,
      body: forecastAsync.when(
        loading: () => _WeatherLoading(language: language),
        error: (_, _) => _WeatherError(
          language: language,
          onRetry: () => ref.invalidate(weatherForecastProvider),
        ),
        data: (forecast) => _WeatherBody(
          forecast: forecast,
          language: language,
          profilePlace: ref.watch(profileProvider).placeOfBirth ?? '',
        ),
      ),
    );
  }
}

void _closeWeatherScreen(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/');
  }
}

class _WeatherLoading extends StatelessWidget {
  final String language;

  const _WeatherLoading({required this.language});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _WeatherHeaderShell(language: language, child: const SizedBox()),
        const Expanded(
          child: Center(
            child: CircularProgressIndicator(color: PanjikaColors.purple),
          ),
        ),
      ],
    );
  }
}

class _WeatherError extends StatelessWidget {
  final String language;
  final VoidCallback onRetry;

  const _WeatherError({required this.language, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _WeatherHeaderShell(language: language, child: const SizedBox()),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppLocalizations.tr(
                      'Weather data is not available right now',
                      language,
                    ),
                    textAlign: TextAlign.center,
                    style: PanjikaFonts.forLanguage(
                      language,
                      size: 16,
                      weight: FontWeight.w600,
                      color: PanjikaColors.ink,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: onRetry,
                    style: FilledButton.styleFrom(
                      backgroundColor: PanjikaColors.purple,
                    ),
                    child: Text(AppLocalizations.tr('Retry', language)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WeatherBody extends ConsumerWidget {
  final WeatherForecast forecast;
  final String language;
  final String profilePlace;

  const _WeatherBody({
    required this.forecast,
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final condition = OpenMeteoWeatherService.weatherLabel(
      forecast.weatherCode,
      language: language,
    );

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _WeatherHeaderShell(
            language: language,
            condition: condition,
            feelsLike: _temp(forecast.feelsLikeC),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _temp(forecast.temperatureC),
                            style: PanjikaFonts.forLanguage(
                              language,
                              size: 72,
                              weight: FontWeight.w800,
                              color: Colors.white,
                              height: 0.95,
                            ),
                          ),
                          Text(
                            condition,
                            style: PanjikaFonts.forLanguage(
                              language,
                              size: 16,
                              weight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: .92),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              _HeaderStat(
                                label: AppLocalizations.tr('Max', language),
                                value: _temp(forecast.maxTempToday),
                                language: language,
                              ),
                              const SizedBox(width: 18),
                              _HeaderStat(
                                label: AppLocalizations.tr(
                                  'Min temp',
                                  language,
                                ),
                                value: _temp(forecast.minTempToday),
                                language: language,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    WeatherConditionIcon(
                      weatherCode: forecast.weatherCode,
                      isDay: forecast.isDay,
                      size: 96,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Center(
                  child: InkWell(
                    onTap: () => showWeatherLocationPicker(
                      context: context,
                      ref: ref,
                      language: language,
                      profilePlace: profilePlace,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.location_on_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  forecast.location.displayLabel(
                                    profilePlace: profilePlace,
                                    language: language,
                                  ),
                                  maxLines: 2,
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  style: PanjikaFonts.forLanguage(
                                    language,
                                    size: 15,
                                    weight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 2),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: Colors.white.withValues(alpha: .85),
                                size: 20,
                              ),
                            ],
                          ),
                          if (forecast.location.adminArea != null &&
                              forecast.location.adminArea!.trim().isNotEmpty &&
                              forecast.location.adminArea !=
                                  forecast.location.cityName) ...[
                            const SizedBox(height: 2),
                            Text(
                              forecast.location.adminArea!,
                              textAlign: TextAlign.center,
                              style: PanjikaFonts.forLanguage(
                                language,
                                size: 12,
                                weight: FontWeight.w500,
                                color: Colors.white.withValues(alpha: .78),
                              ),
                            ),
                          ],
                          Text(
                            AppLocalizations.tr(
                              'Tap to change location',
                              language,
                            ),
                            style: PanjikaFonts.forLanguage(
                              language,
                              size: 10,
                              weight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: .68),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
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
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: forecast.hourlyUpcoming.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final point = forecast.hourlyUpcoming[index];
                return _HourlyCard(
                  point: point,
                  language: language,
                  temp: _temp(point.temperatureC),
                  timeLabel: _hourLabel(point.time, language),
                  rainLabel: _rainLabel(point.precipitationProbability),
                );
              },
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: const RashiOmNativeAd.weatherFeed(),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              AppLocalizations.tr('7-day forecast', language),
              style: PanjikaFonts.forLanguage(
                language,
                size: 18,
                weight: FontWeight.w800,
                color: PanjikaColors.ink,
              ),
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final day = forecast.daily[index];
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: _DailyCard(
                day: day,
                language: language,
                rainLabel: _rainLabel(day.precipitationProbability),
                precipitationMm: day.precipitationSumMm,
                onTap: () => context.push('/weather/day?index=$index'),
              ),
            );
          }, childCount: forecast.daily.length.clamp(0, 7)),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(
              AppLocalizations.tr('Current conditions', language),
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _MetricCard(
                  title: AppLocalizations.tr('Wind', language),
                  value:
                      '${_num(forecast.windSpeedKmh.round())} ${AppLocalizations.tr('km/h', language)}',
                  subtitle: OpenMeteoWeatherService.windCategory(
                    forecast.windSpeedKmh,
                    language: language,
                  ),
                  description:
                      '${AppLocalizations.tr('Direction', language)}: ${OpenMeteoWeatherService.windDirectionLabel(forecast.windDirection)}',
                  icon: Icons.air_rounded,
                  gradient: const [Color(0xFFE8F5E9), Color(0xFFF1FAF1)],
                ),
                const SizedBox(height: 10),
                _MetricCard(
                  title: AppLocalizations.tr('Relative humidity', language),
                  value: '${_num(forecast.humidity)}%',
                  subtitle: OpenMeteoWeatherService.humidityCategory(
                    forecast.humidity,
                    language: language,
                  ),
                  description: AppLocalizations.tr(
                    'High humidity may feel warmer than the actual temperature.',
                    language,
                  ),
                  icon: Icons.water_drop_outlined,
                  gradient: const [Colors.white, Color(0xFFF7FBFF)],
                ),
                const SizedBox(height: 10),
                _MetricCard(
                  title: AppLocalizations.tr('UV Index', language),
                  value: _num(forecast.uvIndex.round()),
                  subtitle: OpenMeteoWeatherService.uvCategory(
                    forecast.uvIndex,
                    language: language,
                  ),
                  description: AppLocalizations.tr(
                    'Check sun exposure before staying outdoors for long.',
                    language,
                  ),
                  icon: Icons.wb_sunny_outlined,
                  gradient: const [Color(0xFFFFF8E1), Color(0xFFFFFBF0)],
                  valueColor: forecast.uvIndex > 5
                      ? const Color(0xFFE65100)
                      : const Color(0xFF1565C0),
                ),
                const SizedBox(height: 10),
                const Center(
                  child: RashiOmMediumRectangleAd(
                    adUnitId: RashiOmNativeAd.weatherMediumRectangleAdUnitId,
                    placement: 'weather_uv',
                  ),
                ),
                const SizedBox(height: 10),
                _MetricCard(
                  title: AppLocalizations.tr('Air pressure', language),
                  value:
                      '${_num(forecast.surfacePressure.round())} ${AppLocalizations.tr('hPa', language)}',
                  subtitle: OpenMeteoWeatherService.pressureCategory(
                    forecast.surfacePressure,
                    language: language,
                  ),
                  description: AppLocalizations.tr(
                    'Stable pressure usually means steady weather.',
                    language,
                  ),
                  icon: Icons.speed_rounded,
                  gradient: const [Color(0xFFE0F7FA), Color(0xFFF0FDFF)],
                ),
                const SizedBox(height: 10),
                _SunCard(
                  sunrise: _formatClock(forecast.sunrise, language),
                  sunset: _formatClock(forecast.sunset, language),
                  language: language,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _hourLabel(DateTime time, String language) {
    var hour = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'pm' : 'am';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    final label = '${hour.toString().padLeft(2, '0')}:$minute$period';
    return language == 'bn' ? BengaliFormat.toBnDigits(label) : label;
  }

  String _formatClock(String raw, String language) {
    return BengaliFormat.formatApiTime(raw, locale: language);
  }
}

class _WeatherHeaderShell extends StatelessWidget {
  final String language;
  final Widget child;
  final String? condition;
  final String? feelsLike;

  const _WeatherHeaderShell({
    required this.language,
    required this.child,
    this.condition,
    this.feelsLike,
  });

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: PanjikaColors.headerGradient),
      child: Padding(
        padding: EdgeInsets.fromLTRB(4, topInset + 6, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 48,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () => _closeWeatherScreen(context),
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
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        AppLocalizations.tr('Weather', language),
                        style: PanjikaFonts.forLanguage(
                          language,
                          size: 18,
                          weight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  if (condition != null)
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          condition!,
                          style: PanjikaFonts.forLanguage(
                            language,
                            size: 13,
                            weight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        if (feelsLike != null)
                          Text(
                            '${AppLocalizations.tr('Feels like', language)}: $feelsLike',
                            style: PanjikaFonts.forLanguage(
                              language,
                              size: 11,
                              weight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: .82),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 0, 0),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  final String label;
  final String value;
  final String language;

  const _HeaderStat({
    required this.label,
    required this.value,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: PanjikaFonts.forLanguage(
            language,
            size: 12,
            weight: FontWeight.w500,
            color: Colors.white.withValues(alpha: .78),
          ),
        ),
        Text(
          value,
          style: PanjikaFonts.forLanguage(
            language,
            size: 16,
            weight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _HourlyCard extends StatelessWidget {
  final WeatherHourlyPoint point;
  final String language;
  final String temp;
  final String timeLabel;
  final String rainLabel;

  const _HourlyCard({
    required this.point,
    required this.language,
    required this.temp,
    required this.timeLabel,
    required this.rainLabel,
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

class _DailyCard extends StatelessWidget {
  final WeatherDailyPoint day;
  final String language;
  final String rainLabel;
  final double precipitationMm;
  final VoidCallback onTap;

  const _DailyCard({
    required this.day,
    required this.language,
    required this.rainLabel,
    required this.precipitationMm,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final locale = language == 'bn' ? 'bn' : (language == 'hi' ? 'hi' : 'en');
    final dayName = DateFormat('EEEE', locale).format(day.date);
    var dateLabel = DateFormat('d MMMM', locale).format(day.date);
    if (language == 'bn') {
      dateLabel = BengaliFormat.toBnDigits(dateLabel);
    }
    final maxTemp = language == 'bn'
        ? BengaliFormat.toBnDigitsInt(day.maxTempC.round())
        : '${day.maxTempC.round()}';
    final minTemp = language == 'bn'
        ? BengaliFormat.toBnDigitsInt(day.minTempC.round())
        : '${day.minTempC.round()}';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: .08),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PanjikaFonts.forLanguage(
                            language,
                            size: 15,
                            weight: FontWeight.w800,
                            color: PanjikaColors.ink,
                          ),
                        ),
                        Text(
                          dateLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PanjikaFonts.forLanguage(
                            language,
                            size: 12,
                            weight: FontWeight.w500,
                            color: PanjikaColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  WeatherConditionIcon(
                    weatherCode: day.weatherCode,
                    isDay: true,
                    size: 36,
                  ),
                  const SizedBox(width: 8),
                  RainChanceBadge(
                    percent: day.precipitationProbability,
                    label: rainLabel,
                    iconSize: 18,
                    compact: true,
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: PanjikaColors.purple.withValues(alpha: .55),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${AppLocalizations.tr('Max', language)} $maxTemp°  /  ${AppLocalizations.tr('Min temp', language)} $minTemp°',
                  style: PanjikaFonts.forLanguage(
                    language,
                    size: 13,
                    weight: FontWeight.w700,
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
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final String description;
  final IconData icon;
  final List<Color> gradient;
  final Color? valueColor;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.gradient,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black.withValues(alpha: .04)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
              Icon(icon, color: const Color(0xFF64B5F6), size: 28),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: valueColor ?? const Color(0xFF1565C0),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: PanjikaColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: PanjikaColors.muted,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _SunCard extends StatelessWidget {
  final String sunrise;
  final String sunset;
  final String language;

  const _SunCard({
    required this.sunrise,
    required this.sunset,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E5),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SunHalf(
              label: AppLocalizations.tr('Sunrise', language),
              time: sunrise,
              icon: Icons.wb_twilight_rounded,
            ),
          ),
          Container(width: 1, height: 48, color: Colors.black12),
          Expanded(
            child: _SunHalf(
              label: AppLocalizations.tr('Sunset', language),
              time: sunset,
              icon: Icons.nights_stay_outlined,
            ),
          ),
        ],
      ),
    );
  }
}

class _SunHalf extends StatelessWidget {
  final String label;
  final String time;
  final IconData icon;

  const _SunHalf({required this.label, required this.time, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFFFFA000), size: 28),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: PanjikaColors.ink,
          ),
        ),
        Text(
          time,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: PanjikaColors.ink,
          ),
        ),
      ],
    );
  }
}
