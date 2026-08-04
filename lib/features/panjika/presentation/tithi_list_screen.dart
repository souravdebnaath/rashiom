import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/panjika_colors.dart';
import '../../../core/widgets/panjika_list_widgets.dart';
import '../../panchang/providers/panchang_providers.dart';
import '../../profile/providers/profile_providers.dart';
import '../data/models/panjika_event_item.dart';
import '../providers/panjika_providers.dart';

class TithiListScreen extends ConsumerWidget {
  final PanjikaTithiKind kind;

  const TithiListScreen({super.key, required this.kind});

  String _title(String language) {
    return switch (kind) {
      PanjikaTithiKind.ekadashi => AppLocalizations.tr('Ekadashi', language),
      PanjikaTithiKind.amavasya => AppLocalizations.tr('Amavasya', language),
      PanjikaTithiKind.purnima => AppLocalizations.tr('Purnima', language),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(profileProvider).language;
    final panchang = ref.watch(todaysPanchangFallbackProvider);
    final eventsAsync = ref.watch(tithiListProvider(kind));

    return PanjikaListScaffold(
      title: _title(language),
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
