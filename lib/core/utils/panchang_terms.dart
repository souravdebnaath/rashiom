/// Localized tithi, paksha, and nakshatra names from API English labels.
class PanchangTerms {
  PanchangTerms._();

  static String tithi(String name, String language) {
    if (language == 'en') return name;
    final key = _normalize(name);
    return _tithi[language]?[key] ?? name;
  }

  static String nakshatra(String name, String language) {
    if (language == 'en') return name;
    final key = _normalize(name);
    return _nakshatra[language]?[key] ?? name;
  }

  static String paksha(String name, String language) {
    if (language == 'en') return name;
    final key = _normalize(name);
    return _paksha[language]?[key] ?? name;
  }

  static String _normalize(String value) {
    return value.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
  }

  static String pakshaShort(String name, String language) {
    if (language == 'en') {
      final key = _normalize(name);
      if (key.contains('krishna')) return 'Krishna';
      if (key.contains('shukla')) return 'Shukla';
      return name;
    }
    final key = _normalize(name);
    return _pakshaShort[language]?[key] ?? paksha(name, language);
  }

  static const _pakshaShort = {
    'hi': {
      'shuklapaksha': 'शुक्ल',
      'krishnapaksha': 'कृष्ण',
      'shukla': 'शुक्ल',
      'krishna': 'कृष्ण',
    },
    'bn': {
      'shuklapaksha': 'শুক্ল',
      'krishnapaksha': 'কৃষ্ণ',
      'shukla': 'শুক্ল',
      'krishna': 'কৃষ্ণ',
    },
  };

  static const _paksha = {
    'hi': {
      'shuklapaksha': 'शुक्ल पक्ष',
      'krishnapaksha': 'कृष्ण पक्ष',
      'shukla': 'शुक्ल पक्ष',
      'krishna': 'कृष्ण पक्ष',
    },
    'bn': {
      'shuklapaksha': 'শুক্ল পক্ষ',
      'krishnapaksha': 'কৃষ্ণ পক্ষ',
      'shukla': 'শুক্ল পক্ষ',
      'krishna': 'কৃষ্ণ পক্ষ',
    },
  };

  static const _tithi = {
    'hi': {
      'pratipada': 'प्रतिपदा',
      'prathama': 'प्रतिपदा',
      'padyami': 'प्रतिपदा',
      'dwitiya': 'द्वितीया',
      'dvitiya': 'द्वितीया',
      'tritiya': 'तृतीया',
      'chaturthi': 'चतुर्थी',
      'panchami': 'पंचमी',
      'shashthi': 'षष्ठी',
      'shashti': 'षष्ठी',
      'saptami': 'सप्तमी',
      'ashtami': 'अष्टमी',
      'navami': 'नवमी',
      'dashami': 'दशमी',
      'ekadashi': 'एकादशी',
      'dwadashi': 'द्वादशी',
      'dvadashi': 'द्वादशी',
      'trayodashi': 'त्रयोदशी',
      'chaturdashi': 'चतुर्दशी',
      'purnima': 'पूर्णिमा',
      'amavasya': 'अमावस्या',
    },
    'bn': {
      'pratipada': 'প্রতিপদ',
      'prathama': 'প্রতিপদ',
      'padyami': 'প্রতিপদ',
      'dwitiya': 'দ্বিতীয়া',
      'dvitiya': 'দ্বিতীয়া',
      'tritiya': 'তৃতীয়া',
      'chaturthi': 'চতুর্থী',
      'panchami': 'পঞ্চমী',
      'shashthi': 'ষষ্ঠী',
      'shashti': 'ষষ্ঠী',
      'saptami': 'সপ্তমী',
      'ashtami': 'অষ্টমী',
      'navami': 'নবমী',
      'dashami': 'দশমী',
      'ekadashi': 'একাদশী',
      'dwadashi': 'দ্বাদশী',
      'dvadashi': 'দ্বাদশী',
      'trayodashi': 'ত্রয়োদশী',
      'chaturdashi': 'চতুর্দশী',
      'purnima': 'পূর্ণিমা',
      'amavasya': 'অমাবস্যা',
    },
  };

  static const _nakshatra = {
    'hi': {
      'ashwini': 'अश्विनी',
      'bharani': 'भरणी',
      'krittika': 'कृत्तिका',
      'rohini': 'रोहिणी',
      'mrigashira': 'मृगशिरा',
      'ardra': 'आर्द्रा',
      'punarvasu': 'पुनर्वसु',
      'pushya': 'पुष्य',
      'ashlesha': 'आश्लेषा',
      'magha': 'मघा',
      'purvaphalguni': 'पूर्व फाल्गुनी',
      'uttaraphalguni': 'उत्तर फाल्गुनी',
      'hasta': 'हस्त',
      'chitra': 'चित्रा',
      'swati': 'स्वाती',
      'vishakha': 'विशाखा',
      'anuradha': 'अनुराधा',
      'jyeshtha': 'ज्येष्ठा',
      'mula': 'मूल',
      'purvaashadha': 'पूर्वाषाढ़ा',
      'uttaraashadha': 'उत्तराषाढ़ा',
      'shravana': 'श्रवण',
      'dhanishta': 'धनिष्ठा',
      'shatabhisha': 'शतभिषा',
      'purvabhadrapada': 'पूर्व भाद्रपद',
      'uttarabhadrapada': 'उत्तर भाद्रपद',
      'revati': 'रेवती',
    },
    'bn': {
      'ashwini': 'অশ্বিনী',
      'bharani': 'ভরণী',
      'krittika': 'কৃত্তিকা',
      'rohini': 'রোহিণী',
      'mrigashira': 'মৃগশিরা',
      'ardra': 'আর্দ্রা',
      'punarvasu': 'পুনর্বসু',
      'pushya': 'পুষ্য',
      'ashlesha': 'আশ্লেষা',
      'magha': 'মঘা',
      'purvaphalguni': 'পূর্ব ফাল্গুনী',
      'uttaraphalguni': 'উত্তর ফাল্গুনী',
      'hasta': 'হস্ত',
      'chitra': 'চিত্রা',
      'swati': 'স্বাতী',
      'vishakha': 'বিশাখা',
      'anuradha': 'অনুরাধা',
      'jyeshtha': 'জ্যেষ্ঠা',
      'mula': 'মূল',
      'purvaashadha': 'পূর্বাষাঢ়া',
      'uttaraashadha': 'উত্তরাষাঢ়া',
      'shravana': 'শ্রবণ',
      'dhanishta': 'ধনিষ্ঠা',
      'shatabhisha': 'শতভিষা',
      'purvabhadrapada': 'পূর্ব ভাদ্রপদ',
      'uttarabhadrapada': 'উত্তর ভাদ্রপদ',
      'revati': 'রেবতী',
    },
  };
}
