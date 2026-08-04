class PanjikaEventItem {
  final String id;
  final String title;
  final String? subtitle;
  final DateTime date;
  final String description;
  final String? imageAsset;
  final String? startLabel;
  final String? endLabel;
  final String? paranLabel;
  final String? extraLine;
  final List<String> jurisdictionCodes;

  const PanjikaEventItem({
    required this.id,
    required this.title,
    required this.date,
    required this.description,
    this.subtitle,
    this.imageAsset,
    this.startLabel,
    this.endLabel,
    this.paranLabel,
    this.extraLine,
    this.jurisdictionCodes = const [],
  });

  bool get isPast {
    final ist = DateTime.now().toUtc().add(
      const Duration(hours: 5, minutes: 30),
    );
    final today = DateTime(ist.year, ist.month, ist.day);
    final target = DateTime(date.year, date.month, date.day);
    return target.isBefore(today);
  }

  int get daysFromToday {
    final ist = DateTime.now().toUtc().add(
      const Duration(hours: 5, minutes: 30),
    );
    final today = DateTime(ist.year, ist.month, ist.day);
    final target = DateTime(date.year, date.month, date.day);
    return target.difference(today).inDays;
  }

  PanjikaEventItem copyWith({
    String? id,
    String? title,
    String? subtitle,
    DateTime? date,
    String? description,
    String? imageAsset,
    String? startLabel,
    String? endLabel,
    String? paranLabel,
    String? extraLine,
    List<String>? jurisdictionCodes,
  }) {
    return PanjikaEventItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      date: date ?? this.date,
      description: description ?? this.description,
      imageAsset: imageAsset ?? this.imageAsset,
      startLabel: startLabel ?? this.startLabel,
      endLabel: endLabel ?? this.endLabel,
      paranLabel: paranLabel ?? this.paranLabel,
      extraLine: extraLine ?? this.extraLine,
      jurisdictionCodes: jurisdictionCodes ?? this.jurisdictionCodes,
    );
  }
}

enum PanjikaTithiKind { ekadashi, amavasya, purnima }

enum HolidayRegion { india, westBengal, tripura }

class ShubhoCeremonyItem {
  final String id;
  final String title;
  final String description;
  final String imageAsset;

  const ShubhoCeremonyItem({
    required this.id,
    required this.title,
    required this.description,
    required this.imageAsset,
  });
}

class AgeProfile {
  final String name;
  final DateTime birthDate;

  const AgeProfile({required this.name, required this.birthDate});

  Map<String, dynamic> toJson() => {
    'name': name,
    'birthDate': birthDate.toIso8601String(),
  };

  factory AgeProfile.fromJson(Map<String, dynamic> json) {
    return AgeProfile(
      name: json['name'] as String? ?? '',
      birthDate: DateTime.parse(json['birthDate'] as String),
    );
  }
}

class AgeBreakdown {
  final int years;
  final int months;
  final int days;
  final int weeks;
  final int weekDays;
  final int totalDays;
  final int hours;
  final int minutes;
  final int seconds;
  final int nextBirthdayMonths;
  final int nextBirthdayDays;
  final String nextBirthdayWeekday;

  const AgeBreakdown({
    required this.years,
    required this.months,
    required this.days,
    required this.weeks,
    required this.weekDays,
    required this.totalDays,
    required this.hours,
    required this.minutes,
    required this.seconds,
    required this.nextBirthdayMonths,
    required this.nextBirthdayDays,
    required this.nextBirthdayWeekday,
  });
}
