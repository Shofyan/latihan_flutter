import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latihan_flutter/models/app_user.dart';
import 'package:latihan_flutter/services/user_api.dart';

void main() {
  const user = AppUser(
    id: 7,
    nama: ' Budi ',
    email: 'BUDI@example.com',
    saldo: 100.5,
  );
  final json = {
    'id': 7,
    'nama': 'Budi',
    'email': 'budi@example.com',
    'umur': null,
    'saldo': 100.5,
  };

  test('default URL honors API_BASE_URL and constructor override', () {
    const configured = String.fromEnvironment('API_BASE_URL');
    expect(
      UserApi.defaultBaseUrl,
      configured.isNotEmpty
          ? configured
          : 'https://latihan-node-two.vercel.app',
    );
    final api = UserApi(baseUrl: 'http://localhost:3100///');
    addTearDown(api.close);
    expect(api.baseUrl, 'http://localhost:3100');
  });

  test('CRUD uses the backend paths, payloads, and 204 response', () async {
    final requests = <http.Request>[];
    final api = UserApi(
      baseUrl: 'http://example.test/',
      client: MockClient((request) async {
        requests.add(request);
        if (request.method == 'DELETE') return http.Response('', 204);
        if (request.method == 'GET' && request.url.path == '/api/users') {
          return http.Response(jsonEncode([json]), 200);
        }
        return http.Response(
          jsonEncode(json),
          request.method == 'POST' ? 201 : 200,
        );
      }),
    );
    addTearDown(api.close);
    expect((await api.getUsers()).single.umur, isNull);
    expect((await api.getUser(7)).saldo, 100.5);
    await api.createUser(user);
    await api.updateUser(user);
    await api.deleteUser(7);
    expect(requests.map((r) => r.method), [
      'GET',
      'GET',
      'POST',
      'PUT',
      'DELETE',
    ]);
    expect(requests.map((r) => r.url.path), [
      '/api/users',
      '/api/users/7',
      '/api/users',
      '/api/users/7',
      '/api/users/7',
    ]);
    expect(jsonDecode(requests[2].body), json);
    expect(jsonDecode(requests[3].body), Map.of(json)..remove('id'));
    expect(requests[2].headers['content-type'], contains('application/json'));
  });

  for (final status in [400, 404, 409, 500]) {
    test('preserves backend error message for $status', () async {
      final api = UserApi(
        client: MockClient(
          (_) async =>
              http.Response('{"message":"Email sudah digunakan."}', status),
        ),
      );
      addTearDown(api.close);
      await expectLater(
        api.createUser(user),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'Email sudah digunakan.',
          ),
        ),
      );
    });
  }
  test('handles unreachable server and invalid JSON', () async {
    final offline = UserApi(
      client: MockClient((_) async => throw http.ClientException('offline')),
    );
    final invalid = UserApi(
      client: MockClient((_) async => http.Response('<html>', 200)),
    );
    addTearDown(offline.close);
    addTearDown(invalid.close);
    await expectLater(offline.getUsers(), throwsA(isA<ApiException>()));
    await expectLater(invalid.getUsers(), throwsA(isA<ApiException>()));
  });
}
