import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';
import 'socket_exception.dart';

/// The only class that talks to the wire (R5).
///
/// * every URL is built with Uri.https;
/// * every request goes through [_send] with one timeout ([defaultTimeout]);
/// * the status code is mapped by [_check], the body by [_decode];
/// * the Bearer token is read from [SecureStore] here and nowhere else (R9).
class ApiClient {
  ApiClient(
    this._client, {
    required this._host,
    required this._secureStore,
    this._timeout = defaultTimeout,
  });

  /// Builds an ApiClient with a real http.Client, so that main.dart does not
  /// need to import package:http (R10).
  factory ApiClient.create({
    required String host,
    required SecureStore secureStore,
  }) {
    return ApiClient(http.Client(), host: host, secureStore: secureStore);
  }

  final http.Client _client;
  final String _host;
  final SecureStore _secureStore;
  final Duration _timeout;

  /// The single place where the timeout is defined. Tests may pass a shorter
  /// one through the constructor so they stay under ten seconds.
  static const Duration defaultTimeout = Duration(seconds: 10);

  String get host => _host;

  Future<Object?> get(
    String path, {
    Map<String, String>? queryParameters,
    bool authenticated = false,
  }) {
    return _send(
      method: 'GET',
      path: path,
      queryParameters: queryParameters,
      authenticated: authenticated,
      expected: const {200},
    );
  }

  Future<Object?> post(
    String path, {
    required Map<String, Object?> body,
    bool authenticated = false,
    Set<int> expected = const {201},
  }) {
    return _send(
      method: 'POST',
      path: path,
      body: body,
      authenticated: authenticated,
      expected: expected,
    );
  }

  Future<Object?> put(
    String path, {
    required Map<String, Object?> body,
    bool authenticated = false,
  }) {
    return _send(
      method: 'PUT',
      path: path,
      body: body,
      authenticated: authenticated,
      expected: const {200},
    );
  }

  Future<Object?> delete(String path, {bool authenticated = false}) {
    return _send(
      method: 'DELETE',
      path: path,
      authenticated: authenticated,
      expected: const {200, 204},
    );
  }

  Future<Object?> _send({
    required String method,
    required String path,
    required Set<int> expected,
    Map<String, String>? queryParameters,
    Map<String, Object?>? body,
    bool authenticated = false,
  }) async {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.https(_host, normalizedPath, queryParameters);

    final request = http.Request(method, uri);
    request.headers['Accept'] = 'application/json';

    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }

    if (authenticated) {
      final token = await _secureStore.readToken();

      if (token == null || token.isEmpty) {
        throw const UnauthorizedException('You are signed out.');
      }

      // The token goes into the header and is never logged (R11).
      request.headers['Authorization'] = 'Bearer $token';
    }

    final stopwatch = Stopwatch()..start();

    try {
      final streamed = await _client.send(request).timeout(_timeout);
      final responseBody = await streamed.stream.bytesToString().timeout(
        _timeout,
      );

      _log(method, uri, '${streamed.statusCode}', stopwatch);

      _check(streamed.statusCode, expected, responseBody);

      return _decode(responseBody);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      _log(method, uri, 'timeout', stopwatch);
      throw const NoConnectionException('The server took too long to answer.');
    } on http.ClientException {
      _log(method, uri, 'no connection', stopwatch);
      throw const NoConnectionException();
    } on Exception catch (error) {
      if (isSocketException(error)) {
        _log(method, uri, 'no connection', stopwatch);
        throw const NoConnectionException();
      }

      rethrow;
    }
  }

  /// Logs method, path, status and time in debug builds only (R11).
  void _log(String method, Uri uri, String status, Stopwatch stopwatch) {
    if (!kDebugMode) return;

    log(
      '$method ${uri.path} $status ${stopwatch.elapsedMilliseconds}ms',
      name: 'api',
    );
  }

  void _check(int statusCode, Set<int> expected, String responseBody) {
    if (expected.contains(statusCode)) return;

    if (statusCode == 401) {
      throw const UnauthorizedException();
    }

    if (statusCode == 404) {
      throw const NotFoundException();
    }

    if (statusCode >= 400 && statusCode < 500) {
      throw ClientRequestException(
        statusCode: statusCode,
        message:
            _serverMessage(responseBody) ??
            'The request failed with status $statusCode.',
      );
    }

    if (statusCode >= 500) {
      throw ServerException(
        statusCode: statusCode,
        message: 'The server failed with status $statusCode.',
      );
    }

    throw BadResponseException('Unexpected HTTP status $statusCode.');
  }

  /// Reads {"message": "..."} from an error body, if the server sent one.
  String? _serverMessage(String responseBody) {
    if (responseBody.isEmpty) return null;

    try {
      final decoded = jsonDecode(responseBody);

      if (decoded is Map && decoded['message'] is String) {
        return decoded['message'] as String;
      }

      return null;
    } on FormatException {
      return null;
    }
  }

  Object? _decode(String responseBody) {
    if (responseBody.isEmpty) return null;

    try {
      return jsonDecode(responseBody);
    } on FormatException {
      throw const BadResponseException('The server returned invalid JSON.');
    }
  }

  void close() {
    _client.close();
  }
}
