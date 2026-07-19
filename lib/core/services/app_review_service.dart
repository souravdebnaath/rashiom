import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppReviewService {
  AppReviewService._();

  static final instance = AppReviewService._();
  static const _rashiReviewRequestedKey =
      'rashiom_review_requested_after_rashi';

  Future<void> requestAfterRashiReveal() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_rashiReviewRequestedKey) ?? false) return;

    try {
      final review = InAppReview.instance;
      if (!await review.isAvailable()) return;
      await review.requestReview();
      await prefs.setBool(_rashiReviewRequestedKey, true);
    } catch (_) {
      // Review prompts are quota-controlled and must never block onboarding.
    }
  }
}
