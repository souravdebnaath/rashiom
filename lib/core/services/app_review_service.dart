import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppReviewService {
  AppReviewService._();

  static final instance = AppReviewService._();
  static const _onboardingReviewRequestedKey =
      'rashiom_review_requested_after_onboarding';
  static const _rashiReviewRequestedKey =
      'rashiom_review_requested_after_rashi';

  Future<void> requestAfterOnboarding() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    await _requestOnce(_onboardingReviewRequestedKey);
  }

  Future<void> requestAfterRashiReveal() async {
    await _requestOnce(_rashiReviewRequestedKey);
  }

  Future<void> _requestOnce(String preferenceKey) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(preferenceKey) ?? false) return;

    try {
      final review = InAppReview.instance;
      if (!await review.isAvailable()) return;
      await review.requestReview();
      await prefs.setBool(preferenceKey, true);
    } catch (_) {
      // Review prompts are quota-controlled and must never block user flows.
    }
  }
}
