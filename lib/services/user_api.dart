import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/app_user.dart';

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class UserApi {
  UserApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      baseUrl = (baseUrl ?? defaultBaseUrl).replaceFirst(RegExp(r'/+$'), '');

  // Compile-time configuration: --dart-define=API_BASE_URL=https://...
  static String get defaultBaseUrl {
    const configured = String.fromEnvironment('API_BASE_URL');
    return configured.isNotEmpty
        ? configured
        : 'https://latihan-node-two.vercel.app';
  }

  final http.Client _client;
  final String baseUrl;

  Future<dynamic> _request(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    try {
      final request = http.Request(
        method,
        Uri.parse('$baseUrl/api/users$path'),
      );
      if (body != null) {
        request.headers['Content-Type'] = 'application/json';
        request.body = jsonEncode(body);
      }
      final response = await (() async => http.Response.fromStream(
        await _client.send(request),
      ))().timeout(const Duration(seconds: 15));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        String message = 'Permintaan gagal (${response.statusCode}).';
        try {
          final error = jsonDecode(response.body);
          if (error is Map && error['message'] is String) {
            message = error['message'] as String;
          }
        } on FormatException {
          /* Non-JSON error from a proxy. */
        }
        throw ApiException(message);
      }
      return response.statusCode == 204 ? null : jsonDecode(response.body);
    } on TimeoutException {
      throw const ApiException(
        'Server terlalu lama merespons. Silakan coba lagi.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Tidak dapat terhubung ke API. Periksa server dan koneksi Anda.',
      );
    } on FormatException {
      throw const ApiException('Respons server tidak valid.');
    }
  }

  Future<List<AppUser>> getUsers() async => (await _request('GET', '') as List)
      .map((item) => AppUser.fromJson(item as Map<String, dynamic>))
      .toList();
  Future<AppUser> getUser(int id) async =>
      AppUser.fromJson(await _request('GET', '/$id') as Map<String, dynamic>);
  Future<AppUser> createUser(AppUser user) async => AppUser.fromJson(
    await _request('POST', '', user.toJson()) as Map<String, dynamic>,
  );
  Future<AppUser> updateUser(AppUser user) async => AppUser.fromJson(
    await _request('PUT', '/${user.id}', user.toJson(includeId: false))
        as Map<String, dynamic>,
  );
  Future<void> deleteUser(int id) async {
    await _request('DELETE', '/$id');
  }

  void close() => _client.close();
}
