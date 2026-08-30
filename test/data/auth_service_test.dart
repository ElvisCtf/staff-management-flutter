import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:staff_management_flutter/core/network/api_client.dart';
import 'package:staff_management_flutter/core/result/failure.dart';
import 'package:staff_management_flutter/core/result/result.dart';
import 'package:staff_management_flutter/data/models/login_models.dart';
import 'package:staff_management_flutter/data/services/auth_service.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient api;
  late AuthService service;
  const request = LoginRequest(
    email: 'eve.holt@reqres.in',
    password: 'cityslicka',
  );

  setUp(() {
    api = _MockApiClient();
    service = AuthService(apiClient: api);
    registerFallbackValue(Uri());
  });

  void stubResult(Result<ApiResponse> result) {
    when(
      () => api.post(
        any(),
        body: any(named: 'body'),
        query: any(named: 'query'),
      ),
    ).thenAnswer((_) async => result);
  }

  test('returns DTO on 200 with token', () async {
    stubResult(
      const Success(ApiResponse(statusCode: 200, body: {'token': 'QpwL5'})),
    );
    final r = await service.login(request);
    final dto = r.dataOrNull;
    expect(dto, isNotNull);
    expect(dto!.token, 'QpwL5');
  });

  test('sends delay=5 query and JSON body', () async {
    stubResult(
      const Success(ApiResponse(statusCode: 200, body: {'token': 'x'})),
    );
    await service.login(request);

    final body = verify(
      () => api.post(
        any(),
        body: captureAny(named: 'body'),
        query: captureAny(named: 'query'),
      ),
    ).captured;
    final sentBody = body.first as Map<String, dynamic>;
    final sentQuery = body.last as Map<String, dynamic>;
    expect(sentBody, {'email': 'eve.holt@reqres.in', 'password': 'cityslicka'});
    expect(sentQuery, {'delay': '5'});
  });

  test('400 maps to AuthFailure', () async {
    stubResult(
      const Success(
        ApiResponse(statusCode: 400, body: {'error': 'Missing password'}),
      ),
    );
    final r = await service.login(request);
    expect(r.failureOrNull, isA<AuthFailure>());
  });

  test('500 maps to ServerFailure', () async {
    stubResult(const Success(ApiResponse(statusCode: 500, body: null)));
    final r = await service.login(request);
    expect(r.failureOrNull, isA<ServerFailure>());
  });

  test('network failure propagates unchanged', () async {
    stubResult(const FailureResult(NetworkFailure()));
    final r = await service.login(request);
    expect(r.failureOrNull, isA<NetworkFailure>());
  });

  test('malformed 200 body maps to UnexpectedFailure', () async {
    stubResult(const Success(ApiResponse(statusCode: 200, body: 'not-a-map')));
    final r = await service.login(request);
    expect(r.failureOrNull, isA<UnexpectedFailure>());
  });
}
