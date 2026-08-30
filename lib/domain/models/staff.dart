/// A single staff member as consumed by the UI (clean, immutable).
class StaffMember {
  const StaffMember({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.avatarUrl,
  });

  final int id;
  final String email;
  final String firstName;
  final String lastName;
  final String avatarUrl;

  String get fullName => '$firstName $lastName';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StaffMember &&
          other.id == id &&
          other.email == email &&
          other.firstName == firstName &&
          other.lastName == lastName &&
          other.avatarUrl == avatarUrl;

  @override
  int get hashCode => Object.hash(id, email, firstName, lastName, avatarUrl);

  @override
  String toString() => 'StaffMember(id: $id, name: $fullName)';
}

/// One page of staff results + pagination metadata.
class StaffPage {
  const StaffPage({
    required this.items,
    required this.page,
    required this.perPage,
    required this.total,
    required this.totalPages,
  });

  const StaffPage.empty()
      : items = const [],
        page = 0,
        perPage = 0,
        total = 0,
        totalPages = 0;

  final List<StaffMember> items;
  final int page;
  final int perPage;
  final int total;
  final int totalPages;

  /// Whether a next page could contain data. Guards against requesting past
  /// the end (reqres returns an empty array beyond `total_pages`).
  bool get hasMore => page < totalPages && items.isNotEmpty;
}
