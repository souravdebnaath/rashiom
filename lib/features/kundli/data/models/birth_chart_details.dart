class BirthPlanetPosition {
  final String name;
  final String sign;
  final String degreeText;

  const BirthPlanetPosition({
    required this.name,
    required this.sign,
    required this.degreeText,
  });
}

class BirthChartDetails {
  final String ascendant;
  final String sunSign;
  final String moonSign;
  final String nakshatra;
  final List<BirthPlanetPosition> planets;

  const BirthChartDetails({
    required this.ascendant,
    required this.sunSign,
    required this.moonSign,
    required this.nakshatra,
    required this.planets,
  });

  static const empty = BirthChartDetails(
    ascendant: '—',
    sunSign: '—',
    moonSign: '—',
    nakshatra: '—',
    planets: [],
  );
}
