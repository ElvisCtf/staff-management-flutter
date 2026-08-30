import '../../core/result/failure.dart';
import '../../core/result/result.dart';
import '../../domain/models/staff.dart';
import '../services/staff_service.dart';

/// Repository abstraction for the paginated staff directory.
abstract interface class StaffRepository {
  /// Fetches the 1-based [page] of staff members, already domain-mapped.
  Future<Result<StaffPage>> fetchPage(int page);
}

/// Maps DTO -> domain and owns the single source of truth for staff pages.
class StaffRepositoryImpl implements StaffRepository {
  StaffRepositoryImpl({required this.service});

  final StaffService service;

  @override
  Future<Result<StaffPage>> fetchPage(int page) async {
    if (page < 1) {
      return const FailureResult(UnexpectedFailure());
    }
    final result = await service.fetchUsers(page);
    return result.map((dto) => dto.toDomain());
  }
}
