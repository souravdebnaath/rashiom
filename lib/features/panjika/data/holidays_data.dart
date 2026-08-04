import '../data/models/panjika_event_item.dart';

class HolidaysData {
  HolidaysData._();

  static List<PanjikaEventItem> forRegion(
    HolidayRegion region,
    String language,
  ) {
    final isBn = language == 'bn';
    return _all
        .where((item) => item.region == region)
        .map(
          (item) => PanjikaEventItem(
            id: item.id,
            title: isBn ? item.titleBn : item.titleEn,
            date: item.date,
            description: isBn ? item.titleBn : item.titleEn,
            extraLine: isBn ? item.typeBn : item.typeEn,
          ),
        )
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  static final _all = [
    _HolidaySeed('in_republic_2025', HolidayRegion.india, 'Republic Day', 'প্রজাতন্ত্র দিবস', DateTime(2025, 1, 26), 'General holiday', 'সাধারণ ছুটি'),
    _HolidaySeed('in_holi_2025', HolidayRegion.india, 'Holi', 'হোলি', DateTime(2025, 3, 14), 'General holiday', 'সাধারণ ছুটি'),
    _HolidaySeed('in_independence_2025', HolidayRegion.india, 'Independence Day', 'স্বাধীনতা দিবস', DateTime(2025, 8, 15), 'General holiday', 'সাধারণ ছুটি'),
    _HolidaySeed('in_gandhi_2025', HolidayRegion.india, 'Gandhi Jayanti', 'গান্ধী জয়ন্তী', DateTime(2025, 10, 2), 'General holiday', 'সাধারণ ছুটি'),
    _HolidaySeed('in_diwali_2025', HolidayRegion.india, 'Diwali', 'দীপাবলি', DateTime(2025, 10, 20), 'General holiday', 'সাধারণ ছুটি'),
    _HolidaySeed('in_republic_2026', HolidayRegion.india, 'Republic Day', 'প্রজাতন্ত্র দিবস', DateTime(2026, 1, 26), 'General holiday', 'সাধারণ ছুটি'),
    _HolidaySeed('in_holi_2026', HolidayRegion.india, 'Holi', 'হোলি', DateTime(2026, 3, 4), 'General holiday', 'সাধারণ ছুটি'),
    _HolidaySeed('in_independence_2026', HolidayRegion.india, 'Independence Day', 'স্বাধীনতা দিবস', DateTime(2026, 8, 15), 'General holiday', 'সাধারণ ছুটি'),
    _HolidaySeed('in_gandhi_2026', HolidayRegion.india, 'Gandhi Jayanti', 'গান্ধী জয়ন্তী', DateTime(2026, 10, 2), 'General holiday', 'সাধারণ ছুটি'),
    _HolidaySeed('in_diwali_2026', HolidayRegion.india, 'Diwali', 'দীপাবলি', DateTime(2026, 11, 8), 'General holiday', 'সাধারণ ছুটি'),
    _HolidaySeed('in_republic_2027', HolidayRegion.india, 'Republic Day', 'প্রজাতন্ত্র দিবস', DateTime(2027, 1, 26), 'General holiday', 'সাধারণ ছুটি'),
    _HolidaySeed('in_holi_2027', HolidayRegion.india, 'Holi', 'হোলি', DateTime(2027, 3, 22), 'General holiday', 'সাধারণ ছুটি'),
    _HolidaySeed('in_independence_2027', HolidayRegion.india, 'Independence Day', 'স্বাধীনতা দিবস', DateTime(2027, 8, 15), 'General holiday', 'সাধারণ ছুটি'),
    _HolidaySeed('wb_noboborsho_2025', HolidayRegion.westBengal, 'Poila Boishakh', 'পহেলা বৈশাখ', DateTime(2025, 4, 15), 'State holiday', 'রাজ্য ছুটি'),
    _HolidaySeed('wb_durga_2025', HolidayRegion.westBengal, 'Durga Puja', 'দুর্গাপূজা', DateTime(2025, 10, 2), 'State holiday', 'রাজ্য ছুটি'),
    _HolidaySeed('wb_kali_2025', HolidayRegion.westBengal, 'Kali Puja', 'কালীপূজা', DateTime(2025, 10, 20), 'State holiday', 'রাজ্য ছুটি'),
    _HolidaySeed('wb_noboborsho_2026', HolidayRegion.westBengal, 'Poila Boishakh', 'পহেলা বৈশাখ', DateTime(2026, 4, 15), 'State holiday', 'রাজ্য ছুটি'),
    _HolidaySeed('wb_durga_2026', HolidayRegion.westBengal, 'Durga Puja', 'দুর্গাপূজা', DateTime(2026, 10, 20), 'State holiday', 'রাজ্য ছুটি'),
    _HolidaySeed('wb_kali_2026', HolidayRegion.westBengal, 'Kali Puja', 'কালীপূজা', DateTime(2026, 11, 8), 'State holiday', 'রাজ্য ছুটি'),
    _HolidaySeed('wb_noboborsho_2027', HolidayRegion.westBengal, 'Poila Boishakh', 'পহেলা বৈশাখ', DateTime(2027, 4, 15), 'State holiday', 'রাজ্য ছুটি'),
    _HolidaySeed('tr_kharchi_2025', HolidayRegion.tripura, 'Kharchi Puja', 'খারচি পূজা', DateTime(2025, 7, 27), 'State holiday', 'রাজ্য ছুটি'),
    _HolidaySeed('tr_garia_2025', HolidayRegion.tripura, 'Garia Puja', 'গারিয়া পূজা', DateTime(2025, 4, 21), 'State holiday', 'রাজ্য ছুটি'),
    _HolidaySeed('tr_kharchi_2026', HolidayRegion.tripura, 'Kharchi Puja', 'খারচি পূজা', DateTime(2026, 7, 27), 'State holiday', 'রাজ্য ছুটি'),
    _HolidaySeed('tr_garia_2026', HolidayRegion.tripura, 'Garia Puja', 'গারিয়া পূজা', DateTime(2026, 4, 21), 'State holiday', 'রাজ্য ছুটি'),
    _HolidaySeed('tr_kharchi_2027', HolidayRegion.tripura, 'Kharchi Puja', 'খারচি পূজা', DateTime(2027, 7, 16), 'State holiday', 'রাজ্য ছুটি'),
    _HolidaySeed('tr_garia_2027', HolidayRegion.tripura, 'Garia Puja', 'গারিয়া পূজা', DateTime(2027, 4, 21), 'State holiday', 'রাজ্য ছুটি'),
  ];
}

class _HolidaySeed {
  final String id;
  final HolidayRegion region;
  final String titleEn;
  final String titleBn;
  final DateTime date;
  final String typeEn;
  final String typeBn;

  const _HolidaySeed(
    this.id,
    this.region,
    this.titleEn,
    this.titleBn,
    this.date,
    this.typeEn,
    this.typeBn,
  );
}
