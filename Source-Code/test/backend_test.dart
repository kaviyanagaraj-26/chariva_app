import 'package:flutter_test/flutter_test.dart';

import 'package:chariva/backend/dart_chariva_backend.dart';

void main() {
  test('serializes favorites round trip', () {
    const backend = DartCharivaBackend();
    final result = backend.deserializeFavorites(backend.serializeFavorites({'sita', 'hanuman'}));
    expect(result, {'sita', 'hanuman'});
  });
}
