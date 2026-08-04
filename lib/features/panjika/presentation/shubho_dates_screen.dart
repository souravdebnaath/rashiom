import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/panjika_colors.dart';
import '../../../core/theme/panjika_fonts.dart';
import '../data/models/panjika_event_item.dart';
import '../../../core/widgets/panjika_list_widgets.dart';
import '../../profile/providers/profile_providers.dart';

class ShubhoDatesScreen extends ConsumerWidget {
  const ShubhoDatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(profileProvider).language;
    final ceremonies = PanjikaStaticData.shubhoCeremonies;

    return PanjikaListScaffold(
      title: AppLocalizations.tr('Auspicious dates', language),
      language: language,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: ceremonies.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = ceremonies[index];
          return Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                showPanjikaEventDetailSheet(
                  context: context,
                  language: language,
                  item: PanjikaEventItem(
                    id: item.id,
                    title: AppLocalizations.tr(item.title, language),
                    date: DateTime.now(),
                    description: AppLocalizations.tr(
                      item.description,
                      language,
                    ),
                  ),
                  hero: PanjikaRoundAssetImage(
                    asset: item.imageAsset,
                    radius: 42,
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    PanjikaRoundAssetImage(asset: item.imageAsset, radius: 30),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.tr(item.title, language),
                            maxLines: 3,
                            overflow: TextOverflow.visible,
                            style: PanjikaFonts.forLanguage(
                              language,
                              size: 16,
                              weight: FontWeight.w800,
                              color: PanjikaColors.purple,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppLocalizations.tr(item.description, language),
                            maxLines: 3,
                            overflow: TextOverflow.visible,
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
                    Icon(
                      Icons.chevron_right_rounded,
                      color: PanjikaColors.purple.withValues(alpha: .5),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
