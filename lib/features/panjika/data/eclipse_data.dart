import '../data/models/panjika_event_item.dart';

class EclipseData {
  EclipseData._();

  static List<PanjikaEventItem> all(String language) {
    final isBn = language == 'bn';
    return _items
        .map(
          (item) => PanjikaEventItem(
            id: item.id,
            title: isBn ? item.titleBn : item.titleEn,
            date: item.date,
            description: isBn ? item.descriptionBn : item.descriptionEn,
            extraLine: isBn ? item.visibilityBn : item.visibilityEn,
          ),
        )
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  static final _items = [
    _EclipseSeed(
      id: 'solar_annular_2024_10_02',
      titleEn: 'Annular Solar Eclipse',
      titleBn: 'কন্দ্রগ্রাস সূর্যগ্রহণ',
      date: DateTime(2024, 10, 2),
      visibilityEn: 'Partial visibility in India',
      visibilityBn: 'ভারতবর্ষে আংশিক দৃশ্যমান',
      descriptionEn: 'Annular solar eclipse on October 2, 2024.',
      descriptionBn: '২ অক্টোবর ২০২৪ কন্দ্রগ্রাস সূর্যগ্রহণ।',
    ),
    _EclipseSeed(
      id: 'lunar_partial_2024_09_18',
      titleEn: 'Partial Lunar Eclipse',
      titleBn: 'আংশিক চন্দ্রগ্রহণ',
      date: DateTime(2024, 9, 18),
      visibilityEn: 'Visible in India',
      visibilityBn: 'ভারতবর্ষে দৃশ্যমান',
      descriptionEn: 'Partial lunar eclipse on September 18, 2024.',
      descriptionBn: '১৮ সেপ্টেম্বর ২০২৪ আংশিক চন্দ্রগ্রহণ।',
    ),
    _EclipseSeed(
      id: 'solar_annular_2025_09_21',
      titleEn: 'Partial Solar Eclipse',
      titleBn: 'আংশিক সূর্যগ্রহণ',
      date: DateTime(2025, 9, 21),
      visibilityEn: 'Visible in India',
      visibilityBn: 'ভারতবর্ষে দৃশ্যমান',
      descriptionEn: 'Partial solar eclipse on September 21, 2025.',
      descriptionBn: '২১ সেপ্টেম্বর ২০২৫ আংশিক সূর্যগ্রহণ।',
    ),
    _EclipseSeed(
      id: 'lunar_total_2025_09_07',
      titleEn: 'Total Lunar Eclipse',
      titleBn: 'পূর্ণগ্রাস চন্দ্রগ্রহণ',
      date: DateTime(2025, 9, 7),
      visibilityEn: 'Visible in India',
      visibilityBn: 'ভারতবর্ষে দৃশ্যমান',
      descriptionEn: 'Total lunar eclipse on September 7, 2025.',
      descriptionBn: '৭ সেপ্টেম্বর ২০২৫ পূর্ণগ্রাস চন্দ্রগ্রহণ।',
    ),
    _EclipseSeed(
      id: 'solar_annular_2026_02_17',
      titleEn: 'Annular Solar Eclipse',
      titleBn: 'কন্দ্রগ্রাস সূর্যগ্রহণ',
      date: DateTime(2026, 2, 17),
      visibilityEn: 'Invisible in India',
      visibilityBn: 'ভারতবর্ষে অদৃশ্য',
      descriptionEn: 'Annular solar eclipse on February 17, 2026.',
      descriptionBn: '১৭ ফেব্রুয়ারি ২০২৬ কন্দ্রগ্রাস সূর্যগ্রহণ।',
    ),
    _EclipseSeed(
      id: 'solar_total_2026_08_12',
      titleEn: 'Total Solar Eclipse',
      titleBn: 'পূর্ণগ্রাস সূর্যগ্রহণ',
      date: DateTime(2026, 8, 12),
      visibilityEn: 'Invisible in India',
      visibilityBn: 'ভারতবর্ষে অদৃশ্য',
      descriptionEn: 'Total solar eclipse on August 12, 2026.',
      descriptionBn: '১২ আগস্ট ২০২৬ পূর্ণগ্রাস সূর্যগ্রহণ।',
    ),
    _EclipseSeed(
      id: 'lunar_partial_2026_08_28',
      titleEn: 'Partial Lunar Eclipse',
      titleBn: 'আংশিক চন্দ্রগ্রহণ',
      date: DateTime(2026, 8, 28),
      visibilityEn: 'Visible in India',
      visibilityBn: 'ভারতবর্ষে দৃশ্যমান',
      descriptionEn: 'Partial lunar eclipse on August 28, 2026.',
      descriptionBn: '২৮ আগস্ট ২০২৬ আংশিক চন্দ্রগ্রহণ।',
    ),
    _EclipseSeed(
      id: 'solar_partial_2027_02_06',
      titleEn: 'Partial Solar Eclipse',
      titleBn: 'আংশিক সূর্যগ্রহণ',
      date: DateTime(2027, 2, 6),
      visibilityEn: 'Invisible in India',
      visibilityBn: 'ভারতবর্ষে অদৃশ্য',
      descriptionEn: 'Partial solar eclipse on February 6, 2027.',
      descriptionBn: '৬ ফেব্রুয়ারি ২০২৭ আংশিক সূর্যগ্রহণ।',
    ),
    _EclipseSeed(
      id: 'lunar_total_2027_08_17',
      titleEn: 'Total Lunar Eclipse',
      titleBn: 'পূর্ণগ্রাস চন্দ্রগ্রহণ',
      date: DateTime(2027, 8, 17),
      visibilityEn: 'Visible in India',
      visibilityBn: 'ভারতবর্ষে দৃশ্যমান',
      descriptionEn: 'Total lunar eclipse on August 17, 2027.',
      descriptionBn: '১৭ আগস্ট ২০২৭ পূর্ণগ্রাস চন্দ্রগ্রহণ।',
    ),
  ];
}

class _EclipseSeed {
  final String id;
  final String titleEn;
  final String titleBn;
  final DateTime date;
  final String visibilityEn;
  final String visibilityBn;
  final String descriptionEn;
  final String descriptionBn;

  const _EclipseSeed({
    required this.id,
    required this.titleEn,
    required this.titleBn,
    required this.date,
    required this.visibilityEn,
    required this.visibilityBn,
    required this.descriptionEn,
    required this.descriptionBn,
  });
}
