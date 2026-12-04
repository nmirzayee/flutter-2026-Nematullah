import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
    this._client,
    this._secureStore, {
    this.host = 'jsonplaceholder.typicode.com',
  });

  /// Production constructor keeps http.Client creation inside core/api.
  /// [host] comes from Env.host (baked in at build time) via main.dart.
  factory ApiClient.production(
    SecureStore secureStore, {
    required String host,
  }) => ApiClient(http.Client(), secureStore, host: host);

  final http.Client _client;
  final SecureStore _secureStore;
  final String host;

  Uri uri(String path, {Map<String, String>? queryParameters}) =>
      Uri.https(host, path, queryParameters);

  Future<Map<String, String>> _headers({bool jsonBody = false}) async {
    final result = <String, String>{'Accept': 'application/json'};
    if (jsonBody) {
      result['Content-Type'] = 'application/json; charset=UTF-8';
    }
    final token = await _secureStore.readToken();
    if (token != null && token.isNotEmpty) {
      result['Authorization'] = 'Bearer $token';
    }
    return result;
  }

  Future<http.Response> _send(Future<http.Response> Function() call) async {
    try {
      final response = await call().timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        developer.log(
          '${response.request?.method} ${response.request?.url.path} → ${response.statusCode}',
          name: 'api',
        );
      }
      return response;
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
  }

  void _check(http.Response response) {
    if (response.statusCode == 401) throw const UnauthorizedException();
    if (response.statusCode == 404) throw const NotFoundException();
    if (response.statusCode >= 500) throw ServerException(response.statusCode);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw BadResponseException(
        'Unexpected HTTP status ${response.statusCode}',
      );
    }
  }

  dynamic _decode(http.Response response) {
    try {
      return jsonDecode(response.body);
    } on FormatException catch (error) {
      throw BadResponseException(error.message);
    }
  }

  Future<dynamic> getJson(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    final headers = await _headers();
    final response = await _send(
      () => _client.get(
        uri(path, queryParameters: queryParameters),
        headers: headers,
      ),
    );
    _check(response);
    return _decode(response);
  }

  Future<dynamic> postJson(String path, Object body) async {
    final headers = await _headers(jsonBody: true);
    final response = await _send(
      () => _client.post(uri(path), headers: headers, body: jsonEncode(body)),
    );
    _check(response);
    return _decode(response);
  }

  void close() => _client.close();
}
