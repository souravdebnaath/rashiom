enum FestivalType {
  all,
  festival,
  ekadashi,
  purnima,
  amavasya,
  auspicious,
  fasting,
  eclipse,
  holiday,
}

class Festival {
  final String name;
  final String nameHindi;
  final DateTime date;
  final FestivalType type;
  final String description;
  final bool isPanIndiaHoliday;

  const Festival({
    required this.name,
    required this.nameHindi,
    required this.date,
    required this.type,
    required this.description,
    this.isPanIndiaHoliday = false,
  });

  String get formattedDate {
    final months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month]} ${date.year}';
  }

  IconType get iconType {
    switch (type) {
      case FestivalType.ekadashi:
        return IconType.fasting;
      case FestivalType.purnima:
        return IconType.purnima;
      case FestivalType.amavasya:
        return IconType.amavasya;
      case FestivalType.auspicious:
        return IconType.auspicious;
      case FestivalType.fasting:
        return IconType.fasting;
      case FestivalType.eclipse:
        return IconType.eclipse;
      case FestivalType.holiday:
        return IconType.holiday;
      default:
        return IconType.festival;
    }
  }
}

enum IconType {
  festival,
  fasting,
  purnima,
  amavasya,
  auspicious,
  eclipse,
  holiday,
}
