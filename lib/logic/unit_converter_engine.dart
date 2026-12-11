class UnitItem {
  final String id;
  final String nameAr;
  final String symbol;
  final double toBaseFactor;

  const UnitItem({
    required this.id,
    required this.nameAr,
    required this.symbol,
    required this.toBaseFactor,
  });
}

class UnitCategory {
  final String id;
  final String nameAr;
  final List<UnitItem> units;

  const UnitCategory({
    required this.id,
    required this.nameAr,
    required this.units,
  });
}

class UnitConverterEngine {
  UnitConverterEngine._();

  static const List<UnitCategory> categories = [
    UnitCategory(
      id: 'length',
      nameAr: 'الطول',
      units: [
        UnitItem(id: 'm', nameAr: 'متر', symbol: 'm', toBaseFactor: 1.0),
        UnitItem(id: 'km', nameAr: 'كيلومتر', symbol: 'km', toBaseFactor: 1000.0),
        UnitItem(id: 'cm', nameAr: 'سنتيمتر', symbol: 'cm', toBaseFactor: 0.01),
        UnitItem(id: 'mm', nameAr: 'ملليمتر', symbol: 'mm', toBaseFactor: 0.001),
        UnitItem(id: 'mi', nameAr: 'ميل', symbol: 'mi', toBaseFactor: 1609.344),
        UnitItem(id: 'yd', nameAr: 'ياردة', symbol: 'yd', toBaseFactor: 0.9144),
        UnitItem(id: 'ft', nameAr: 'قدم', symbol: 'ft', toBaseFactor: 0.3048),
        UnitItem(id: 'in', nameAr: 'بوصة', symbol: 'in', toBaseFactor: 0.0254),
      ],
    ),
    UnitCategory(
      id: 'weight',
      nameAr: 'الوزن',
      units: [
        UnitItem(id: 'kg', nameAr: 'كيلوغرام', symbol: 'kg', toBaseFactor: 1.0),
        UnitItem(id: 'g', nameAr: 'غرام', symbol: 'g', toBaseFactor: 0.001),
        UnitItem(id: 'mg', nameAr: 'ملليغرام', symbol: 'mg', toBaseFactor: 1e-6),
        UnitItem(id: 't', nameAr: 'طن متري', symbol: 't', toBaseFactor: 1000.0),
        UnitItem(id: 'lb', nameAr: 'باوند (رطل)', symbol: 'lb', toBaseFactor: 0.45359237),
        UnitItem(id: 'oz', nameAr: 'أونصة', symbol: 'oz', toBaseFactor: 0.02834952),
      ],
    ),
    UnitCategory(
      id: 'temperature',
      nameAr: 'الحرارة',
      units: [
        UnitItem(id: 'c', nameAr: 'مئوية (سيلسيوس)', symbol: '°C', toBaseFactor: 1.0),
        UnitItem(id: 'f', nameAr: 'فهرنهايت', symbol: '°F', toBaseFactor: 1.0),
        UnitItem(id: 'k', nameAr: 'كلفن', symbol: 'K', toBaseFactor: 1.0),
      ],
    ),
    UnitCategory(
      id: 'area',
      nameAr: 'المساحة',
      units: [
        UnitItem(id: 'sqm', nameAr: 'متر مربع', symbol: 'm²', toBaseFactor: 1.0),
        UnitItem(id: 'sqkm', nameAr: 'كيلومتر مربع', symbol: 'km²', toBaseFactor: 1e6),
        UnitItem(id: 'ha', nameAr: 'هكتار', symbol: 'ha', toBaseFactor: 10000.0),
        UnitItem(id: 'acre', nameAr: 'فدان (Acre)', symbol: 'ac', toBaseFactor: 4046.8564),
        UnitItem(id: 'sqft', nameAr: 'قدم مربع', symbol: 'ft²', toBaseFactor: 0.092903),
      ],
    ),
    UnitCategory(
      id: 'volume',
      nameAr: 'الحجم',
      units: [
        UnitItem(id: 'l', nameAr: 'لتر', symbol: 'L', toBaseFactor: 1.0),
        UnitItem(id: 'ml', nameAr: 'ملليلتر', symbol: 'mL', toBaseFactor: 0.001),
        UnitItem(id: 'cbm', nameAr: 'متر مكعب', symbol: 'm³', toBaseFactor: 1000.0),
        UnitItem(id: 'gal', nameAr: 'غالون أمريكي', symbol: 'gal', toBaseFactor: 3.78541178),
      ],
    ),
    UnitCategory(
      id: 'speed',
      nameAr: 'السرعة',
      units: [
        UnitItem(id: 'kmh', nameAr: 'كم / ساعة', symbol: 'km/h', toBaseFactor: 1.0),
        UnitItem(id: 'ms', nameAr: 'متر / ثانية', symbol: 'm/s', toBaseFactor: 3.6),
        UnitItem(id: 'mph', nameAr: 'ميل / ساعة', symbol: 'mph', toBaseFactor: 1.609344),
        UnitItem(id: 'kn', nameAr: 'عقدة بحرية', symbol: 'kn', toBaseFactor: 1.852),
      ],
    ),
    UnitCategory(
      id: 'data',
      nameAr: 'البيانات',
      units: [
        UnitItem(id: 'mb', nameAr: 'ميغابايت', symbol: 'MB', toBaseFactor: 1.0),
        UnitItem(id: 'b', nameAr: 'بايت', symbol: 'B', toBaseFactor: 1 / (1024 * 1024)),
        UnitItem(id: 'kb', nameAr: 'كيلوبايت', symbol: 'KB', toBaseFactor: 1 / 1024),
        UnitItem(id: 'gb', nameAr: 'غيغابايت', symbol: 'GB', toBaseFactor: 1024.0),
        UnitItem(id: 'tb', nameAr: 'تيرابايت', symbol: 'TB', toBaseFactor: 1024.0 * 1024.0),
      ],
    ),
    UnitCategory(
      id: 'time',
      nameAr: 'الوقت',
      units: [
        UnitItem(id: 'min', nameAr: 'دقيقة', symbol: 'min', toBaseFactor: 60.0),
        UnitItem(id: 'sec', nameAr: 'ثانية', symbol: 's', toBaseFactor: 1.0),
        UnitItem(id: 'hr', nameAr: 'ساعة', symbol: 'hr', toBaseFactor: 3600.0),
        UnitItem(id: 'day', nameAr: 'يوم', symbol: 'd', toBaseFactor: 86400.0),
        UnitItem(id: 'wk', nameAr: 'أسبوع', symbol: 'wk', toBaseFactor: 604800.0),
      ],
    ),
  ];

  static double convert({
    required String categoryId,
    required UnitItem from,
    required UnitItem to,
    required double value,
  }) {
    if (from.id == to.id) return value;

    if (categoryId == 'temperature') {
      return _convertTemperature(from.id, to.id, value);
    }

    final baseValue = value * from.toBaseFactor;
    return baseValue / to.toBaseFactor;
  }

  static double _convertTemperature(String fromId, String toId, double val) {
    double celsius;
    switch (fromId) {
      case 'f':
        celsius = (val - 32.0) * 5.0 / 9.0;
        break;
      case 'k':
        celsius = val - 273.15;
        break;
      default:
        celsius = val;
    }

    switch (toId) {
      case 'f':
        return (celsius * 9.0 / 5.0) + 32.0;
      case 'k':
        return celsius + 273.15;
      default:
        return celsius;
    }
  }
}