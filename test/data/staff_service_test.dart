import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:staff_management_flutter/core/network/api_client.dart';
import 'package:staff_management_flutter/core/result/failure.dart';
import 'package:staff_management_flutter/core/result/result.dart';
import 'package:staff_management_flutter/data/services/staff_service.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient api;
  late StaffService service;

  setUp(() {
    api = _MockApiClient();
    service = StaffService(apiClient: api);
    registerFallbackValue(Uri());
  });

  void stub(Result<ApiResponse> result) {
    when(() => api.get(any(), query: any(named: 'query')))
        .thenAnswer((_) async => result);
  }

  test('200 returns parsed page and sends ?page=n', () async {
    stub(
      const Success(
        ApiResponse(
          statusCode: 200,
          body: {
            'page': 2,
            'per_page': 6,
            'total': 12,
            'total_pages': 2,
            'data': [
              {
                'id': 7,
                'email': 'a@b.c',
                'first_name': 'A',
                'last_name': 'B',
                'avatar': 'x',
              },
            ],
          },
        ),
      ),
    );

    final r = await service.fetchUsers(2);

    final query =
        verify(() => api.get(any(), query: captureAny(named: 'query')))
                .captured
                .single
            as Map<String, dynamic>;
    expect(query, {'page': 2});
    expect(r.dataOrNull?.page, 2);
    expect(r.dataOrNull?.data.single.firstName, 'A');
  });

  test('500 maps to ServerFailure', () async {
    stub(const Success(ApiResponse(statusCode: 500, body: null)));
    final r = await service.fetchUsers(1);
    expect(r.failureOrNull, isA<ServerFailure>());
  });

  test('401 maps to AuthFailure', () async {
    stub(const Success(ApiResponse(statusCode: 401, body: {})));
    final r = await service.fetchUsers(1);
    expect(r.failureOrNull, isA<AuthFailure>());
  });

  test('network failure propagates', () async {
    stub(const FailureResult(NetworkFailure()));
    final r = await service.fetchUsers(1);
    expect(r.failureOrNull, isA<NetworkFailure>());
  });

  test('malformed body maps to UnexpectedFailure', () async {
    stub(const Success(ApiResponse(statusCode: 200, body: 'garbage')));
    final r = await service.fetchUsers(1);
    expect(r.failureOrNull, isA<UnexpectedFailure>());
  });
}
