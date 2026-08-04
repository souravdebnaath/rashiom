import '../../../core/localization/app_localizations.dart';
import 'models/panjika_event_item.dart';

/// Verified tithi dates for Kolkata (IST, sunrise-based panchang).
/// Sources: Drik Panchang / ShreeKundli 2026 calendars.
class PanjikaTithiReference {
  PanjikaTithiReference._();

  static List<PanjikaEventItem> eventsFor({
    required PanjikaTithiKind kind,
    required int year,
    required String language,
  }) {
    final rows = switch (kind) {
      PanjikaTithiKind.ekadashi => _ekadashi[year] ?? const [],
      PanjikaTithiKind.purnima => _purnima[year] ?? const [],
      PanjikaTithiKind.amavasya => _amavasya[year] ?? const [],
    };
    return rows
        .map(
          (row) => PanjikaEventItem(
            id: 'ref_${kind.name}_${row.date.toIso8601String().split('T').first}',
            title: row.nameKey == null
                ? AppLocalizations.tr(_defaultTitle(kind), language)
                : AppLocalizations.tr(row.nameKey!, language),
            subtitle: AppLocalizations.tr(row.pakshaKey, language),
            date: row.date,
            description: row.nameKey == null
                ? AppLocalizations.tr(_defaultTitle(kind), language)
                : AppLocalizations.tr(row.nameKey!, language),
          ),
        )
        .toList();
  }

  static String _defaultTitle(PanjikaTithiKind kind) {
    return switch (kind) {
      PanjikaTithiKind.ekadashi => 'Ekadashi',
      PanjikaTithiKind.amavasya => 'Amavasya',
      PanjikaTithiKind.purnima => 'Purnima',
    };
  }

  static final _ekadashi = {
    2026: [
      _RefRow(DateTime(2026, 1, 14), 'Shattila Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 1, 29), 'Jaya Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 2, 13), 'Vijaya Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 2, 27), 'Amalaki Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 3, 15), 'Papamochani Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 3, 29), 'Kamada Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 4, 13), 'Varuthini Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 4, 27), 'Mohini Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 5, 13), 'Apara Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 5, 27), 'Padmini Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 6, 11), 'Parama Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 6, 25), 'Nirjala Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 7, 11), 'Yogini Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 7, 25), 'Devshayani Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 8, 9), 'Kamika Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 8, 23), 'Shravana Putrada Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 9, 7), 'Aja Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 9, 22), 'Parivartini Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 10, 6), 'Indira Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 10, 22), 'Papankusha Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 11, 5), 'Rama Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 11, 21), 'Devutthana Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 12, 4), 'Utpanna Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 12, 20), 'Mokshada Ekadashi', 'Shukla Paksha'),
    ],
    2025: [
      _RefRow(DateTime(2025, 1, 25), 'Shattila Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 2, 9), 'Jaya Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 2, 24), 'Vijaya Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 3, 10), 'Amalaki Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 3, 26), 'Papamochani Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 4, 9), 'Kamada Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 4, 24), 'Varuthini Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 5, 8), 'Mohini Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 5, 23), 'Apara Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 6, 6), 'Padmini Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 6, 22), 'Nirjala Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 7, 6), 'Devshayani Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 7, 21), 'Kamika Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 8, 4), 'Shravana Putrada Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 8, 19), 'Aja Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 9, 3), 'Parivartini Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 9, 17), 'Indira Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 10, 3), 'Papankusha Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 10, 17), 'Rama Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 11, 1), 'Devutthana Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 11, 15), 'Utpanna Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 12, 1), 'Mokshada Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 12, 15), 'Saphala Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 12, 30), 'Putrada Ekadashi', 'Shukla Paksha'),
    ],
    2027: [
      _RefRow(DateTime(2027, 1, 3), 'Saphala Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 1, 18), 'Putrada Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 2, 2), 'Shattila Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 2, 17), 'Jaya Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 3, 4), 'Vijaya Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 3, 19), 'Amalaki Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 4, 3), 'Papamochani Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 4, 17), 'Kamada Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 5, 2), 'Varuthini Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 5, 17), 'Mohini Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 6, 1), 'Apara Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 6, 15), 'Padmini Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 6, 30), 'Nirjala Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 7, 15), 'Devshayani Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 7, 30), 'Kamika Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 8, 13), 'Shravana Putrada Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 8, 28), 'Aja Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 9, 12), 'Parivartini Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 9, 26), 'Indira Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 10, 12), 'Papankusha Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 10, 26), 'Rama Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 11, 10), 'Devutthana Ekadashi', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 11, 25), 'Utpanna Ekadashi', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 12, 10), 'Mokshada Ekadashi', 'Shukla Paksha'),
    ],
  };

  static final _purnima = {
    2026: [
      _RefRow(DateTime(2026, 1, 3), 'Pausha Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 2, 1), 'Magha Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 3, 3), 'Phalguna Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 4, 2), 'Chaitra Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 5, 1), 'Buddha Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 5, 31), 'Jyeshtha Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 6, 29), 'Ashadha Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 7, 29), 'Guru Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 8, 28), 'Raksha Bandhan', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 9, 26), 'Bhadrapada Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 10, 25), 'Ashwin Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 11, 24), 'Kartik Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2026, 12, 24), 'Margashirsha Purnima', 'Shukla Paksha'),
    ],
    2025: [
      _RefRow(DateTime(2025, 1, 13), 'Pausha Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 2, 12), 'Magha Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 3, 14), 'Phalguna Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 4, 13), 'Chaitra Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 5, 12), 'Buddha Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 6, 11), 'Ashadha Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 7, 10), 'Guru Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 8, 9), 'Raksha Bandhan', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 9, 7), 'Bhadrapada Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 10, 7), 'Ashwin Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 11, 5), 'Kartik Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2025, 12, 4), 'Margashirsha Purnima', 'Shukla Paksha'),
    ],
    2027: [
      _RefRow(DateTime(2027, 1, 2), 'Pausha Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 1, 31), 'Magha Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 3, 2), 'Phalguna Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 4, 1), 'Chaitra Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 4, 30), 'Buddha Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 5, 30), 'Jyeshtha Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 6, 28), 'Ashadha Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 7, 28), 'Guru Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 8, 26), 'Raksha Bandhan', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 9, 25), 'Bhadrapada Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 10, 24), 'Ashwin Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 11, 23), 'Kartik Purnima', 'Shukla Paksha'),
      _RefRow(DateTime(2027, 12, 23), 'Margashirsha Purnima', 'Shukla Paksha'),
    ],
  };

  static final _amavasya = {
    2026: [
      _RefRow(DateTime(2026, 1, 18), 'Magha Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 2, 17), 'Phalguna Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 3, 18), 'Chaitra Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 4, 17), 'Vaishakha Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 5, 16), 'Jyeshtha Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 6, 14), 'Ashadha Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 7, 14), 'Shravana Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 8, 12), 'Bhadrapada Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 9, 10), 'Ashwin Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 10, 10), 'Kartik Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 11, 8), 'Diwali Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2026, 12, 8), 'Margashirsha Amavasya', 'Krishna Paksha'),
    ],
    2025: [
      _RefRow(DateTime(2025, 1, 29), 'Magha Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 2, 28), 'Phalguna Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 3, 29), 'Chaitra Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 4, 27), 'Vaishakha Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 5, 27), 'Jyeshtha Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 6, 25), 'Ashadha Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 7, 25), 'Shravana Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 8, 23), 'Bhadrapada Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 9, 21), 'Ashwin Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 10, 21), 'Kartik Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 11, 20), 'Diwali Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2025, 12, 19), 'Margashirsha Amavasya', 'Krishna Paksha'),
    ],
    2027: [
      _RefRow(DateTime(2027, 1, 7), 'Pausha Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 2, 6), 'Magha Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 3, 8), 'Phalguna Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 4, 6), 'Chaitra Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 5, 6), 'Vaishakha Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 6, 4), 'Jyeshtha Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 7, 4), 'Ashadha Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 8, 2), 'Shravana Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 9, 1), 'Bhadrapada Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 9, 30), 'Ashwin Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 10, 29), 'Kartik Amavasya', 'Krishna Paksha'),
      _RefRow(DateTime(2027, 11, 28), 'Diwali Amavasya', 'Krishna Paksha'),
    ],
  };
}

class _RefRow {
  final DateTime date;
  final String? nameKey;
  final String pakshaKey;

  _RefRow(this.date, this.nameKey, this.pakshaKey);
}
