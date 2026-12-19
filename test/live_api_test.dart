import 'package:flutter_test/flutter_test.dart';
import 'package:latihan_flutter/models/app_user.dart';
import 'package:latihan_flutter/services/user_api.dart';

void main() {
  test('real latihan-node CRUD round trip', () async {
    final api = UserApi(
      baseUrl: const String.fromEnvironment(
        'LOCAL_API_BASE_URL',
        defaultValue: 'http://127.0.0.1:3100',
      ),
    );
    addTearDown(api.close);
    // This test writes data; keep it isolated from production configuration.
    final uri = Uri.parse(api.baseUrl);
    expect(
      ['localhost', '127.0.0.1', '::1'],
      contains(uri.host),
      reason: 'CRUD integration tests must use a local backend.',
    );
    final id = 1000000000 + DateTime.now().microsecondsSinceEpoch % 1000000000;
    final user = AppUser(
      id: id,
      nama: 'Flutter Test',
      email: 'flutter-$id@example.com',
      saldo: 12.5,
    );
    var created = false;
    try {
      await api.createUser(user);
      created = true;
      expect((await api.getUser(id)).saldo, 12.5);
      expect((await api.getUsers()).any((u) => u.id == id), isTrue);
      final updated = await api.updateUser(
        AppUser(id: id, nama: 'Flutter Updated', email: user.email, umur: 21),
      );
      expect(updated.nama, 'Flutter Updated');
      expect(updated.umur, 21);
      await api.deleteUser(id);
      created = false;
      await expectLater(api.getUser(id), throwsA(isA<ApiException>()));
    } finally {
      if (created) await api.deleteUser(id);
    }
  }, skip: !const bool.fromEnvironment('LIVE_API'));
}
