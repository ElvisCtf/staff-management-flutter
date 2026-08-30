import '../../domain/models/staff.dart';

/// Raw DTO for one user entry in `GET /users`.
class UserDto {
  const UserDto({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.avatar,
  });

  factory UserDto.fromJson(Map<String, dynamic> json) => UserDto(
        id: (json['id'] as num?)?.toInt() ?? 0,
        email: json['email'] as String? ?? '',
        firstName: json['first_name'] as String? ?? '',
        lastName: json['last_name'] as String? ?? '',
        avatar: json['avatar'] as String? ?? '',
      );

  final int id;
  final String email;
  final String firstName;
  final String lastName;
  final String avatar;

  StaffMember toDomain() => StaffMember(
        id: id,
        email: email,
        firstName: firstName,
        lastName: lastName,
        avatarUrl: avatar,
      );
}

/// Raw DTO for the paginated `GET /users` envelope.
class UsersPageDto {
  const UsersPageDto({
    required this.page,
    required this.perPage,
    required this.total,
    required this.totalPages,
    required this.data,
  });

  factory UsersPageDto.fromJson(Map<String, dynamic> json) {
    final raw = json['data'];
    return UsersPageDto(
      page: (json['page'] as num?)?.toInt() ?? 1,
      perPage: (json['per_page'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
      totalPages: (json['total_pages'] as num?)?.toInt() ?? 0,
      data: raw is List
          ? raw
              .whereType<Map<String, dynamic>>()
              .map(UserDto.fromJson)
              .toList(growable: false)
          : const [],
    );
  }

  final int page;
  final int perPage;
  final int total;
  final int totalPages;
  final List<UserDto> data;

  StaffPage toDomain() => StaffPage(
        items: data.map((dto) => dto.toDomain()).toList(growable: false),
        page: page,
        perPage: perPage,
        total: total,
        totalPages: totalPages,
      );
}
