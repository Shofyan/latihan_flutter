import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latihan_flutter/screens/users_page.dart';
import 'package:latihan_flutter/services/user_api.dart';

void main() {
  testWidgets('loads, validates, creates, searches, edits and deletes user', (
    tester,
  ) async {
    final users = <Map<String, dynamic>>[];
    final api = UserApi(
      client: MockClient((request) async {
        if (request.method == 'POST') {
          users.add(jsonDecode(request.body) as Map<String, dynamic>);
          return http.Response(jsonEncode(users.single), 201);
        }
        if (request.method == 'PUT') {
          users[0] = {
            'id': users.single['id'],
            ...jsonDecode(request.body) as Map<String, dynamic>,
          };
          return http.Response(jsonEncode(users.single), 200);
        }
        if (request.method == 'DELETE') {
          users.clear();
          return http.Response('', 204);
        }
        return http.Response(jsonEncode(users), 200);
      }),
    );
    addTearDown(api.close);
    await tester.pumpWidget(MaterialApp(home: UsersPage(api: api)));
    await tester.pumpAndSettle();
    expect(
      find.text('Belum ada user. Tambahkan user pertama Anda.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Tambah user'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Nama wajib diisi.'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '7');
    await tester.enterText(fields.at(1), 'Budi');
    await tester.enterText(fields.at(2), 'budi@example.com');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Budi'), findsOneWidget);
    expect(users.single['umur'], isNull);
    await tester.enterText(find.byType(TextField).first, 'no match');
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada user yang cocok.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit Budi'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), 'Budi Baru');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Budi Baru'), findsOneWidget);
    await tester.tap(find.byTooltip('Hapus Budi Baru'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(users, hasLength(1));
    await tester.tap(find.byTooltip('Hapus Budi Baru'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(users, isEmpty);
    expect(
      find.text('Belum ada user. Tambahkan user pertama Anda.'),
      findsOneWidget,
    );
  });

  testWidgets('shows connection error and retries', (tester) async {
    var fail = true;
    final api = UserApi(
      client: MockClient((_) async {
        if (fail) throw http.ClientException('offline');
        return http.Response('[]', 200);
      }),
    );
    addTearDown(api.close);
    await tester.pumpWidget(MaterialApp(home: UsersPage(api: api)));
    await tester.pumpAndSettle();
    expect(find.text('Coba lagi'), findsOneWidget);
    fail = false;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(
      find.text('Belum ada user. Tambahkan user pertama Anda.'),
      findsOneWidget,
    );
  });
}
