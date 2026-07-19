import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_art.dart';
import '../../home/presentation/widgets/rashiom_native_ad.dart';
import '../services/notification_service.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late Future<List<StoredNotification>> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = NotificationService().storedNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CosmicBackground(
        child: SafeArea(
          child: FutureBuilder<List<StoredNotification>>(
            future: _notifications,
            builder: (context, snapshot) {
              final items = snapshot.data ?? const <StoredNotification>[];
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.maybePop(context),
                          icon: const Icon(
                            Icons.chevron_left_rounded,
                            color: AppColors.onBackground,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Notifications',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body(
                              color: AppColors.onBackground,
                            ).copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        IconButton(
                          onPressed: () async {
                            await NotificationService()
                                .clearStoredNotifications();
                            if (mounted) {
                              setState(() {
                                _notifications = Future.value(const []);
                              });
                            }
                          },
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.onBackground,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const RashiOmNativeAd(height: 156),
                    const SizedBox(height: 14),
                    if (items.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight.withValues(alpha: 0.82),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: AppColors.gold.withValues(alpha: 0.24),
                          ),
                        ),
                        child: Text(
                          'No notifications yet.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySmall(
                            color: AppColors.subtitle,
                          ),
                        ),
                      )
                    else
                      for (final item in items)
                        Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceLight.withValues(
                              alpha: 0.84,
                            ),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: AppColors.gold.withValues(alpha: 0.22),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.gold.withValues(alpha: 0.16),
                                  border: Border.all(
                                    color: AppColors.gold.withValues(
                                      alpha: 0.32,
                                    ),
                                  ),
                                ),
                                child: Icon(
                                  _iconFor(item.type),
                                  color: AppColors.gold,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: AppTextStyles.bodySmall(
                                        color: AppColors.onBackground,
                                      ).copyWith(fontWeight: FontWeight.w900),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.body,
                                      style: AppTextStyles.caption(
                                        color: AppColors.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                  ],
                ),
              );
            },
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
      default:
        return Icons.notifications_rounded;
    }
  }
}
