class HindiFormat {
  HindiFormat._();

  static const _hiDigits = ['०', '१', '२', '३', '४', '५', '६', '७', '८', '९'];

  static String toHiDigits(String value) {
    return value.replaceAllMapped(RegExp(r'[0-9]'), (match) {
      return _hiDigits[int.parse(match.group(0)!)];
    });
  }

  static String toHiDigitsInt(int value) => toHiDigits('$value');
}
