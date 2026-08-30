import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:staff_management_flutter/core/network/api_client.dart';
import 'package:staff_management_flutter/core/result/failure.dart';
import 'package:staff_management_flutter/core/result/result.dart';

class _MockClient extends Mock implements http.Client {}

void main() {
  late _MockClient client;
  late ApiClient api;

  setUpAll(() => registerFallbackValue(Uri.parse('https://reqres.in/api')));

  setUp(() {
    client = _MockClient();
    api = ApiClient(
      httpClient: client,
      baseUrl: 'https://reqres.in/api',
      apiKey: 'secret-key',
      timeout: const Duration(seconds: 2),
    );
  });

  tearDown(() => api.dispose());

  http.Response resp(int code, [Object? body]) => http.Response(
    body is String ? body : jsonEncode(body),
    code,
    headers: const {'content-type': 'application/json'},
  );

  group('headers & url', () {
    test('GET sends x-api-key and builds url with query', () async {
      when(() => client.get(any(), headers: any(named: 'headers')))
          .thenAnswer((_) async => resp(200, {'ok': true}));

      await api.get('/users', query: {'page': 2});

      final uri = verify(
        () => client.get(captureAny(), headers: captureAny(named: 'headers')),
      ).captured;
      final capturedUri = uri.first as Uri;
      final headers = uri.last as Map<String, String>;

      expect(capturedUri.toString(), 'https://reqres.in/api/users?page=2');
      expect(headers['x-api-key'], 'secret-key');
      expect(headers['Accept'], 'application/json');
    });

    test('omits x-api-key when empty', () async {
      final noKey = ApiClient(
        httpClient: client,
        baseUrl: 'https://x',
        apiKey: '',
      );
      when(() => client.get(any(), headers: any(named: 'headers')))
          .thenAnswer((_) async => resp(200, {}));
      await noKey.get('/y');
      final headers =
          verify(() => client.get(any(), headers: captureAny(named: 'headers')))
                  .captured
                  .single
              as Map<String, String>;
      expect(headers.containsKey('x-api-key'), isFalse);
      noKey.dispose();
    });
  });

  group('response decoding', () {
    test('decodes JSON body on 200 into Success', () async {
      when(() => client.get(any(), headers: any(named: 'headers')))
          .thenAnswer((_) async => resp(200, {'token': 'abc'}));

      final r = await api.get('/login');
      expect(r, isA<Success<ApiResponse>>());
      final data = (r as Success<ApiResponse>).data;
      expect(data.isSuccessful, isTrue);
      expect(data.body['token'], 'abc');
    });

    test('empty body decodes to null', () async {
      when(
        () => client.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => http.Response('', 204));
      final r = await api.post('/logout', body: {'a': 1});
      expect((r as Success<ApiResponse>).data.body, isNull);
      expect(r.data.statusCode, 204);
    });
  });

  group('transport error mapping', () {
    test('SocketException -> NetworkFailure', () async {
      when(() => client.get(any(), headers: any(named: 'headers')))
          .thenThrow(const SocketException('offline'));
      final r = await api.get('/users');
      expect(r.failureOrNull, isA<NetworkFailure>());
    });

    test('ClientException -> NetworkFailure', () async {
      when(() => client.get(any(), headers: any(named: 'headers')))
          .thenThrow(http.ClientException('bad'));
      final r = await api.get('/users');
      expect(r.failureOrNull, isA<NetworkFailure>());
    });

    test('timeout -> NetworkFailure', () async {
      when(() => client.get(any(), headers: any(named: 'headers')))
          .thenAnswer((_) => Completer<http.Response>().future);
      final r = await api.get('/users');
      expect(r.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('failureForStatus', () {
    test('maps 4xx auth codes and 5xx server codes', () {
      expect(failureForStatus(400), isA<AuthFailure>());
      expect(failureForStatus(401), isA<AuthFailure>());
      expect(failureForStatus(403), isA<AuthFailure>());
      expect(failureForStatus(500), isA<ServerFailure>());
      expect(failureForStatus(503), isA<ServerFailure>());
      expect(failureForStatus(404), isA<UnexpectedFailure>());
    });
  });
}
