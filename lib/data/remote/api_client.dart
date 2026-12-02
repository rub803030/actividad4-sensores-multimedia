import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../security/access_token_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient({
    required Uri baseUri,
    required AccessTokenStore tokenStore,
    http.Client? client,
  }) : _baseUri = _normalizeBaseUri(baseUri),
       _accessTokenStore = tokenStore,
       _client = client ?? http.Client();

  static const Duration _requestTimeout = Duration(seconds: 15);

  final Uri _baseUri;
  final AccessTokenStore _accessTokenStore;
  final http.Client _client;

  Future<Object?> get(String path) => _send('GET', path);

  Future<Object?> post(String path, {Object? body}) =>
      _send('POST', path, body: body);

  Future<Object?> _send(String method, String path, {Object? body}) async {
    final request = http.Request(method, _resolvePath(path))
      ..headers['Accept'] = 'application/json';
    final token = await _accessTokenStore.readToken();
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (body != null) {
      request
        ..headers['Content-Type'] = 'application/json'
        ..body = jsonEncode(body);
    }

    try {
      final response = await _client.send(request).timeout(_requestTimeout);
      final responseBody = await response.stream.bytesToString().timeout(
        _requestTimeout,
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          message: 'The server rejected the request.',
          statusCode: response.statusCode,
        );
      }
      if (responseBody.isEmpty) return null;
      return jsonDecode(responseBody);
    } on ApiException {
      rethrow;
    } on TimeoutException catch (error) {
      throw ApiException(message: 'The request timed out.', cause: error);
    } on http.ClientException catch (error) {
      throw ApiException(message: 'The network request failed.', cause: error);
    } on FormatException catch (error) {
      throw ApiException(
        message: 'The server returned invalid JSON.',
        cause: error,
      );
    }
  }

  Uri _resolvePath(String path) {
    final pathUri = Uri.parse(path);
    if (pathUri.hasScheme ||
        pathUri.hasAuthority ||
        pathUri.userInfo.isNotEmpty) {
      throw ArgumentError.value(path, 'path', 'Must be a relative API path.');
    }

    final resolved = _baseUri.resolveUri(pathUri);
    if (resolved.scheme != _baseUri.scheme ||
        resolved.host != _baseUri.host ||
        resolved.port != _baseUri.port) {
      throw ArgumentError.value(path, 'path', 'Must stay on the API origin.');
    }
    return resolved;
  }

  static Uri _normalizeBaseUri(Uri uri) {
    if (uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw ArgumentError.value(
        uri,
        'baseUri',
        'Use an HTTPS API URI without credentials, query, or fragment.',
      );
    }
    final path = uri.path.endsWith('/') ? uri.path : '${uri.path}/';
    return uri.replace(path: path);
  }

  void close() {
    _client.close();
  }
}
