import 'dart:convert';

import 'package:actividad_sensores_multimedia/data/remote/api_client.dart';
import 'package:actividad_sensores_multimedia/data/remote/api_exception.dart';
import 'package:actividad_sensores_multimedia/data/security/access_token_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

void main() {
  test('sends Bearer token and decodes JSON', () async {
    final tokenStore = _FakeTokenStore('signed.jwt.token');
    final client = _FakeHttpClient((request) async {
      expect(request.url, Uri.https('api.example.test', '/v1/records'));
      expect(request.headers['Authorization'], 'Bearer signed.jwt.token');
      return http.Response('{"ok":true}', 200);
    });
    final api = ApiClient(
      baseUri: Uri.https('api.example.test', '/v1'),
      tokenStore: tokenStore,
      client: client,
    );

    final response = await api.get('records');

    expect(response, {'ok': true});
    api.close();
  });

  test('surfaces non-success HTTP status as an API exception', () async {
    final client = _FakeHttpClient(
      (_) async => http.Response('{"error":"unauthorized"}', 401),
    );
    final api = ApiClient(
      baseUri: Uri.https('api.example.test', '/'),
      tokenStore: _FakeTokenStore(null),
      client: client,
    );

    await expectLater(
      api.get('private'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.statusCode,
          'statusCode',
          401,
        ),
      ),
    );
    api.close();
  });

  test('rejects API paths that change the request origin', () async {
    final api = ApiClient(
      baseUri: Uri.https('api.example.test', '/'),
      tokenStore: _FakeTokenStore('signed.jwt.token'),
      client: _FakeHttpClient((_) async => http.Response('{}', 200)),
    );

    await expectLater(
      api.get('https://other.example.test/steal'),
      throwsArgumentError,
    );
    api.close();
  });

  test('surfaces malformed JSON instead of returning a fallback', () async {
    final api = ApiClient(
      baseUri: Uri.https('api.example.test', '/'),
      tokenStore: _FakeTokenStore(null),
      client: _FakeHttpClient((_) async => http.Response('{', 200)),
    );

    await expectLater(api.get('records'), throwsA(isA<ApiException>()));
    api.close();
  });

  test('surfaces network failures as API exceptions', () async {
    final api = ApiClient(
      baseUri: Uri.https('api.example.test', '/'),
      tokenStore: _FakeTokenStore(null),
      client: _FakeHttpClient((_) async {
        throw http.ClientException('offline');
      }),
    );

    await expectLater(api.get('records'), throwsA(isA<ApiException>()));
    api.close();
  });
}

class _FakeTokenStore implements AccessTokenStore {
  _FakeTokenStore(this.token);

  final String? token;

  @override
  Future<void> clearToken() async {}

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> writeToken(String token) async {}
}

class _FakeHttpClient extends http.BaseClient {
  _FakeHttpClient(this.handler);

  final Future<http.Response> Function(http.BaseRequest request) handler;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await handler(request);
    return http.StreamedResponse(
      Stream.value(utf8.encode(response.body)),
      response.statusCode,
      headers: response.headers,
    );
  }
}
