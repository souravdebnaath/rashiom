import '../../calendar/data/mock/festival_data.dart';

/// Resolves the next upcoming festival date for puja / panjika features.
class PanjikaFestivalLookup {
  PanjikaFestivalLookup._();

  static DateTime? nextDateForPuja(String pujaId) {
    final festivalName = switch (pujaId) {
      'lakshmi' => 'Diwali',
      'durga' => 'Durga Puja',
      'ganesh' => 'Ganesh Chaturthi',
      'shiv' => 'Maha Shivaratri',
      'hanuman' => 'Hanuman Jayanti',
      'kali' => 'Diwali',
      'saraswati' => 'Vasant Panchami',
      'vishnu' => 'Devshayani Ekadashi',
      'navgraha' => 'Makar Sankranti',
      _ => null,
    };
    if (festivalName == null) return null;
    return nextDateForFestival(festivalName);
  }

  static DateTime? nextDateForFestival(String festivalName) {
    final ist = DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30));
    final today = DateTime(ist.year, ist.month, ist.day);
    final matches = festivalData
        .where(
          (f) =>
              f.name == festivalName &&
              !DateTime(f.date.year, f.date.month, f.date.day).isBefore(today),
        )
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return matches.isEmpty ? null : matches.first.date;
  }
}
