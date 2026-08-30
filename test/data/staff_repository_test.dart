import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:staff_management_flutter/core/result/failure.dart';
import 'package:staff_management_flutter/core/result/result.dart';
import 'package:staff_management_flutter/data/models/users_models.dart';
import 'package:staff_management_flutter/data/repositories/staff_repository.dart';
import 'package:staff_management_flutter/data/services/staff_service.dart';

class _MockStaffService extends Mock implements StaffService {}

void main() {
  late _MockStaffService service;
  late StaffRepositoryImpl repo;

  setUp(() {
    service = _MockStaffService();
    repo = StaffRepositoryImpl(service: service);
  });

  test('maps DTO page to domain StaffPage', () async {
    when(() => service.fetchUsers(any())).thenAnswer((_) async => const Success(
          UsersPageDto(
            page: 1,
            perPage: 1,
            total: 1,
            totalPages: 1,
            data: [
              UserDto(
                id: 4,
                email: 'a@b.co',
                firstName: 'Ann',
                lastName: 'Lee',
                avatar: 'u.png',
              ),
            ],
          ),
        ));

    final r = await repo.fetchPage(1);
    final page = r.dataOrNull;
    expect(page, isNotNull);
    expect(page!.items.single.firstName, 'Ann');
    expect(page.items.single.avatarUrl, 'u.png');
    expect(page.hasMore, isFalse);
    verify(() => service.fetchUsers(1)).called(1);
  });

  test('propagates service failure untouched', () async {
    when(() => service.fetchUsers(any()))
        .thenAnswer((_) async => const FailureResult(ServerFailure()));
    final r = await repo.fetchPage(3);
    expect(r.failureOrNull, isA<ServerFailure>());
  });

  test('rejects non-positive pages without calling the service', () async {
    final r = await repo.fetchPage(0);
    expect(r.failureOrNull, isA<UnexpectedFailure>());
    verifyNever(() => service.fetchUsers(any()));
  });
}
