import 'package:flutter_test/flutter_test.dart';
import 'package:pro_smart_calc/logic/math_engine.dart';

void main() {
  test('MathEngine basic evaluation smoke test', () {
    final res = MathEngine.evaluate('2+3*4', isDegree: true);
    expect(res, 14.0);
  });
}