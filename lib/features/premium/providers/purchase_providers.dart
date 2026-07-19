import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../profile/providers/profile_providers.dart';

final isPremiumProvider = Provider<bool>((ref) {
  return ref.watch(profileProvider).isPremium;
});
