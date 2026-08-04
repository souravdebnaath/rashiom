import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/panjika_colors.dart';
import '../../../core/widgets/panjika_list_widgets.dart';
import '../../panchang/providers/panchang_providers.dart';
import '../../profile/providers/profile_providers.dart';
import '../providers/panjika_providers.dart';

class EclipseScreen extends ConsumerWidget {
  const EclipseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(profileProvider).language;
    final panchang = ref.watch(todaysPanchangFallbackProvider);
    final eventsAsync = ref.watch(eclipseListProvider);

    return PanjikaListScaffold(
      title: AppLocalizations.tr('Eclipse', language),
      language: language,
      todayPanchang: panchang,
      child: eventsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: PanjikaColors.purple),
        ),
        error: (_, _) => Center(
          child: Text(
            AppLocalizations.tr('Could not load events right now', language),
          ),
        ),
        data: (items) => PanjikaListBody(items: items, language: language),
      ),
    );
  }
}
