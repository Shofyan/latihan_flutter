import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:latihan_flutter/services/user_api.dart';

void main() {
  test('deployed API health, list, detail and CORS (read only)', () async {
    // The app's real default and API_BASE_URL override apply here.
    final api = UserApi();
    final client = http.Client();
    addTearDown(api.close);
    addTearDown(client.close);
    final health = await client
        .get(Uri.parse('${api.baseUrl}/api/health'))
        .timeout(const Duration(seconds: 25));
    expect(health.statusCode, 200);
    expect(jsonDecode(health.body), containsPair('database', 'connected'));
    final users = await api.getUsers();
    if (users.isNotEmpty) {
      final detail = await api.getUser(users.first.id);
      expect(detail.id, users.first.id);
    }
    const origin = 'http://localhost:54321';
    final response = await client
        .get(Uri.parse('${api.baseUrl}/api/users'), headers: {'Origin': origin})
        .timeout(const Duration(seconds: 25));
    expect(response.statusCode, 200);
    expect(response.headers['access-control-allow-origin'], origin);
    final preflight = await client
        .send(
          http.Request('OPTIONS', Uri.parse('${api.baseUrl}/api/users'))
            ..headers.addAll({
              'Origin': origin,
              'Access-Control-Request-Method': 'PUT',
              'Access-Control-Request-Headers': 'content-type',
            }),
        )
        .timeout(const Duration(seconds: 25));
    await preflight.stream.drain<void>();
    expect(preflight.statusCode, 204);
    expect(preflight.headers['access-control-allow-origin'], origin);
    expect(preflight.headers['access-control-allow-methods'], contains('PUT'));
    expect(
      preflight.headers['access-control-allow-headers']?.toLowerCase(),
      contains('content-type'),
    );
  }, skip: !const bool.fromEnvironment('READ_ONLY_API'));
}
