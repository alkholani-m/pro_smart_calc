enum NumberBase {
  hex(16, 'HEX'),
  dec(10, 'DEC'),
  oct(8, 'OCT'),
  bin(2, 'BIN');

  final int radix;
  final String label;
  const NumberBase(this.radix, this.label);
}

class ProgrammerEngine {
  ProgrammerEngine._();

  static int? parseInput(String raw, NumberBase base) {
    final cleaned = raw.trim().toUpperCase();
    if (cleaned.isEmpty) return 0;
    return int.tryParse(cleaned, radix: base.radix);
  }

  static String formatToBase(int value, NumberBase base) {
    if (value == 0) return '0';
    final raw = value.toRadixString(base.radix).toUpperCase();
    if (base == NumberBase.bin || base == NumberBase.hex) {
      return _groupDigits(raw, 4);
    }
    return raw;
  }

  static String _groupDigits(String str, int groupSize) {
    final buffer = StringBuffer();
    final rem = str.length % groupSize;
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (i - rem) % groupSize == 0) {
        buffer.write(' ');
      }
      buffer.write(str[i]);
    }
    return buffer.toString();
  }

  static int applyBitwiseOp({
    required int a,
    required int b,
    required String op,
  }) {
    switch (op) {
      case 'AND':
        return a & b;
      case 'OR':
        return a | b;
      case 'XOR':
        return a ^ b;
      case 'NAND':
        return ~(a & b);
      case 'NOR':
        return ~(a | b);
      case 'SHL':
        return a << (b.clamp(0, 32));
      case 'SHR':
        return a >> (b.clamp(0, 32));
      default:
        return b;
    }
  }

  static int bitwiseNot(int a) {
    // قناع 32-بت نظيف لعرض المتمم الثنائي بوضوح
    return (~a) & 0xFFFFFFFF;
  }
}