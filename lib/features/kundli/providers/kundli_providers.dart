import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/free_astrology_api_service.dart';
import '../data/models/birth_chart_details.dart';
import '../../profile/providers/profile_providers.dart';

final birthChartDetailsProvider =
    FutureProvider.autoDispose<BirthChartDetails>((ref) async {
      final profile = ref.watch(profileProvider);
      try {
        return await FreeAstrologyApiService.instance.fetchBirthChartDetails(
          profile,
        );
      } catch (_) {
        return BirthChartDetails.empty;
      }
    });

final vedicChartSvgProvider = FutureProvider.autoDispose<String>((ref) async {
  final profile = ref.watch(profileProvider);
  return FreeAstrologyApiService.instance.fetchVedicChartSvg(profile);
});

final natalChartSvgProvider = FutureProvider.autoDispose<String>((ref) async {
  final profile = ref.watch(profileProvider);
  ref.keepAlive();
  return FreeAstrologyApiService.instance.fetchNatalChartSvg(profile);
});
