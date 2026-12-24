import 'package:flutter_test/flutter_test.dart';
import 'package:senior_sync/core/models/user.dart';

void main() {
  test('User serializes and deserializes JSON', () {
    const User user = User(
      id: 'user-1',
      name: 'Alex',
      email: 'alex@example.com',
      phone: '555-0100',
    );

    final User restored = User.fromJson(user.toJson());

    expect(restored.id, 'user-1');
    expect(restored.name, 'Alex');
    expect(restored.email, 'alex@example.com');
    expect(restored.phone, '555-0100');
  });
}
