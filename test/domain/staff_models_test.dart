import 'package:flutter_test/flutter_test.dart';
import 'package:staff_management_flutter/data/models/users_models.dart';
import 'package:staff_management_flutter/domain/models/staff.dart';

void main() {
  group('UsersPageDto', () {
    test('fromJson parses full envelope', () {
      final dto = UsersPageDto.fromJson(const {
        'page': 1,
        'per_page': 6,
        'total': 12,
        'total_pages': 2,
        'data': [
          {
            'id': 1,
            'email': 'george.bluth@reqres.in',
            'first_name': 'George',
            'last_name': 'Bluth',
            'avatar': 'https://x/1.jpg',
          },
        ],
      });

      expect(dto.page, 1);
      expect(dto.totalPages, 2);
      expect(dto.data.single.firstName, 'George');
      expect(dto.data.single.lastName, 'Bluth');
    });

    test('tolerates missing/incorrect fields', () {
      final dto = UsersPageDto.fromJson(const {'data': 'not-a-list'});
      expect(dto.page, 1);
      expect(dto.totalPages, 0);
      expect(dto.data, isEmpty);
    });

    test('toDomain maps to StaffPage with correct hasMore', () {
      const dto = UsersPageDto(
        page: 1,
        perPage: 6,
        total: 12,
        totalPages: 2,
        data: [
          UserDto(
            id: 7,
            email: 'm@m.io',
            firstName: 'Mad',
            lastName: 'Michael',
            avatar: 'a',
          ),
        ],
      );
      final page = dto.toDomain();
      expect(
        page.items.single,
        const StaffMember(
          id: 7,
          email: 'm@m.io',
          firstName: 'Mad',
          lastName: 'Michael',
          avatarUrl: 'a',
        ),
      );
      expect(page.hasMore, isTrue);
    });
  });

  group('StaffPage.hasMore', () {
    test('true while current page < total_pages and items present', () {
      const page = StaffPage(
        items: [
          StaffMember(
            id: 1,
            email: '',
            firstName: '',
            lastName: '',
            avatarUrl: '',
          ),
        ],
        page: 1,
        perPage: 6,
        total: 12,
        totalPages: 2,
      );
      expect(page.hasMore, isTrue);
    });

    test('false on last page', () {
      const page = StaffPage(
        items: [
          StaffMember(
            id: 1,
            email: '',
            firstName: '',
            lastName: '',
            avatarUrl: '',
          ),
        ],
        page: 2,
        perPage: 6,
        total: 12,
        totalPages: 2,
      );
      expect(page.hasMore, isFalse);
    });

    test('false for an empty page (guards requests past the end)', () {
      const page = StaffPage(
        items: [],
        page: 3,
        perPage: 6,
        total: 12,
        totalPages: 5,
      );
      expect(page.hasMore, isFalse);
    });

    test('StaffMember.fullName concatenates', () {
      const m = StaffMember(
        id: 1,
        email: '',
        firstName: 'John',
        lastName: 'Doe',
        avatarUrl: '',
      );
      expect(m.fullName, 'John Doe');
    });
  });
}
