import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/panjika_colors.dart';
import '../../../core/theme/panjika_fonts.dart';
import '../../home/presentation/widgets/rashiom_native_ad.dart';
import '../../profile/providers/profile_providers.dart';
import '../services/notification_service.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  late Future<_NotificationViewData> _data;

  @override
  void initState() {
    super.initState();
    _data = _loadData();
  }

  Future<_NotificationViewData> _loadData() async {
    final inbox = await NotificationService().storedNotifications();
    final plan = await _loadProgrammablePlan();
    return _NotificationViewData(inbox: inbox, plan: plan);
  }

  Future<List<_NotificationCampaign>> _loadProgrammablePlan() async {
    try {
      final raw = await rootBundle.loadString(
        'assets/rashiom_programmable_notification_engine.json',
      );
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const [];
      final campaigns = decoded['campaigns'];
      if (campaigns is! List) return const [];
      return campaigns
          .whereType<Map>()
          .map(
            (item) =>
                _NotificationCampaign.fromJson(Map<String, dynamic>.from(item)),
          )
          .where((item) => item.title.isNotEmpty)
          .take(5)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  void _refresh() {
    setState(() {
      _data = _loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final language = profile.language;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F0F7),
      body: FutureBuilder<_NotificationViewData>(
        future: _data,
        builder: (context, snapshot) {
          final data = snapshot.data ?? _NotificationViewData.empty;
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _WeatherNotificationHeader(
                  language: language,
                  unreadCount: data.inbox.length,
                  onBack: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    } else {
                      context.go('/');
                    }
                  },
                  onClear: data.inbox.isEmpty
                      ? null
                      : () async {
                          await NotificationService()
                              .clearStoredNotifications();
                          _refresh();
                        },
                ),
              ),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(14, 12, 14, 4),
                  child: RashiOmNativeAd.feedCompact(
                    adUnitId: RashiOmNativeAd.topAdUnitId,
                  ),
                ),
              ),
              if (data.inbox.isEmpty)
                SliverToBoxAdapter(
                  child: _EmptyNotifications(language: language),
                )
              else
                SliverList.separated(
                  itemCount: data.inbox.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = data.inbox[index];
                    return Padding(
                      padding: EdgeInsets.fromLTRB(
                        14,
                        index == 0 ? 12 : 0,
                        14,
                        0,
                      ),
                      child: _NotificationCard(
                        item: item,
                        language: language,
                        onTap: () => _openNotification(context, item),
                      ),
                    );
                  },
                ),
              SliverToBoxAdapter(
                child: _ProgrammablePlanSection(
                  language: language,
                  campaigns: data.plan,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          );
        },
      ),
    );
  }

  void _openNotification(BuildContext context, StoredNotification item) {
    final route = item.route?.trim();
    if (route == null || route.isEmpty) return;
    context.go(route);
  }
}

class _WeatherNotificationHeader extends StatelessWidget {
  final String language;
  final int unreadCount;
  final VoidCallback onBack;
  final VoidCallback? onClear;

  const _WeatherNotificationHeader({
    required this.language,
    required this.unreadCount,
    required this.onBack,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        12,
        MediaQuery.paddingOf(context).top + 8,
        12,
        18,
      ),
      decoration: const BoxDecoration(gradient: PanjikaColors.headerGradient),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              ),
              Expanded(
                child: Text(
                  AppLocalizations.tr('Notifications', language),
                  textAlign: TextAlign.center,
                  style: PanjikaFonts.forLanguage(
                    language,
                    size: 20,
                    weight: FontWeight.w900,
                  ).copyWith(color: Colors.white),
                ),
              ),
              IconButton(
                onPressed: onClear,
                icon: Icon(
                  Icons.delete_sweep_outlined,
                  color: onClear == null ? Colors.white38 : Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: .18),
                  ),
                ),
                child: const Icon(
                  Icons.cloud_done_rounded,
                  color: PanjikaColors.gold,
                  size: 34,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.tr('Stay Updated', language),
                      style: PanjikaFonts.forLanguage(
                        language,
                        size: 22,
                        weight: FontWeight.w900,
                      ).copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppLocalizations.tr(
                        'Rashifal, puja dates, weather and bhakti alerts in one place.',
                        language,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          PanjikaFonts.forLanguage(
                            language,
                            size: 13,
                            weight: FontWeight.w700,
                          ).copyWith(
                            color: Colors.white.withValues(alpha: .78),
                            height: 1.3,
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .15),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$unreadCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final StoredNotification item;
  final String language;
  final VoidCallback onTap;

  const _NotificationCard({
    required this.item,
    required this.language,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final canOpen = item.route != null && item.route!.isNotEmpty;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: canOpen ? onTap : null,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _iconColor(item.type).withValues(alpha: .12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _iconFor(item.type),
                  color: _iconColor(item.type),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: PanjikaFonts.forLanguage(
                              language,
                              size: 15,
                              weight: FontWeight.w900,
                            ).copyWith(color: const Color(0xFF30183B)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _timeAgo(item.createdAt, language),
                          style: const TextStyle(
                            color: Color(0xFF8E7B98),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.body,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: PanjikaFonts.forLanguage(
                        language,
                        size: 12.5,
                        weight: FontWeight.w700,
                      ).copyWith(color: const Color(0xFF66566F), height: 1.35),
                    ),
                    if (canOpen) ...[
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          const Icon(
                            Icons.touch_app_rounded,
                            size: 14,
                            color: PanjikaColors.sundayRed,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            AppLocalizations.tr('Open update', language),
                            style: const TextStyle(
                              color: PanjikaColors.sundayRed,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFor(String type) {
    switch (type) {
      case 'festival':
        return Icons.celebration_rounded;
      case 'lucky_time':
        return Icons.access_time_filled_rounded;
      case 'reflection':
        return Icons.nights_stay_rounded;
      case 'horoscope':
        return Icons.auto_awesome_rounded;
      default:
        return Icons.notifications_active_rounded;
    }
  }

  Color _iconColor(String type) {
    switch (type) {
      case 'festival':
        return const Color(0xFFE77919);
      case 'lucky_time':
        return const Color(0xFF0D7D72);
      case 'reflection':
        return const Color(0xFF7250B8);
      case 'horoscope':
        return PanjikaColors.sundayRed;
      default:
        return const Color(0xFF4B3A55);
    }
  }

  String _timeAgo(DateTime createdAt, String language) {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return AppLocalizations.tr('now', language);
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inDays < 1) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }
}

class _ProgrammablePlanSection extends StatelessWidget {
  final String language;
  final List<_NotificationCampaign> campaigns;

  const _ProgrammablePlanSection({
    required this.language,
    required this.campaigns,
  });

  @override
  Widget build(BuildContext context) {
    if (campaigns.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.tr('Recommended alerts', language),
            style: PanjikaFonts.forLanguage(
              language,
              size: 18,
              weight: FontWeight.w900,
            ).copyWith(color: const Color(0xFF30183B)),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 122,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: campaigns.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final campaign = campaigns[index];
                return _CampaignCard(campaign: campaign, language: language);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CampaignCard extends StatelessWidget {
  final _NotificationCampaign campaign;
  final String language;

  const _CampaignCard({required this.campaign, required this.language});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 228,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9DFED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                color: PanjikaColors.sundayRed,
                size: 18,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  campaign.timeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF8E7B98),
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.tr(campaign.title, language),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: PanjikaFonts.forLanguage(
              language,
              size: 14,
              weight: FontWeight.w900,
            ).copyWith(color: const Color(0xFF30183B), height: 1.2),
          ),
          const Spacer(),
          Text(
            campaign.frequency,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF66566F),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyNotifications extends StatelessWidget {
  final String language;

  const _EmptyNotifications({required this.language});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.notifications_none_rounded,
              color: PanjikaColors.gold,
              size: 42,
            ),
            const SizedBox(height: 10),
            Text(
              AppLocalizations.tr('No notifications yet.', language),
              textAlign: TextAlign.center,
              style: PanjikaFonts.forLanguage(
                language,
                size: 15,
                weight: FontWeight.w900,
              ).copyWith(color: const Color(0xFF30183B)),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationViewData {
  final List<StoredNotification> inbox;
  final List<_NotificationCampaign> plan;

  const _NotificationViewData({required this.inbox, required this.plan});

  static const empty = _NotificationViewData(inbox: [], plan: []);
}

class _NotificationCampaign {
  final String id;
  final String title;
  final String timeLabel;
  final String frequency;

  const _NotificationCampaign({
    required this.id,
    required this.title,
    required this.timeLabel,
    required this.frequency,
  });

  factory _NotificationCampaign.fromJson(Map<String, dynamic> json) {
    final trigger = json['trigger'] is Map
        ? Map<String, dynamic>.from(json['trigger'] as Map)
        : const <String, dynamic>{};
    final frequency = json['frequency'] is Map
        ? Map<String, dynamic>.from(json['frequency'] as Map)
        : const <String, dynamic>{};
    final copies = json['copy_variants'] is List
        ? json['copy_variants'] as List
        : const [];
    final firstCopy = copies.whereType<Map>().isEmpty
        ? const <String, dynamic>{}
        : Map<String, dynamic>.from(copies.whereType<Map>().first);
    return _NotificationCampaign(
      id: json['id']?.toString() ?? '',
      title: firstCopy['title']?.toString() ?? json['id']?.toString() ?? '',
      timeLabel:
          '${trigger['preferred_window'] ?? 'smart'} • ${trigger['local_time_default'] ?? 'best time'}',
      frequency:
          'Max ${frequency['max_per_day'] ?? frequency['max_per_event'] ?? 1}/day',
    );
  }
}
