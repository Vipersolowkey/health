import 'package:flutter_test/flutter_test.dart';
import 'package:smart_health_assistant/core/utils/validators.dart';

void main() {
  test('numberInRange rejects out of range values', () {
    expect(
      Validators.numberInRange('12', 'Age', min: 13, max: 120),
      isNotNull,
    );
    expect(
      Validators.numberInRange('30', 'Age', min: 13, max: 120),
      isNull,
    );
  });

  test('password validator rejects short password', () {
    expect(Validators.password('123'), isNotNull);
    expect(Validators.password('123456'), isNull);
  });
}
