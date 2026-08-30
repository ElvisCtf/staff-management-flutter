import '../../core/network/api_client.dart';
import '../../core/result/failure.dart';
import '../../core/result/result.dart';
import '../models/users_models.dart';

/// Thin wrapper over the staff list endpoint (`GET /users?page=n`).
class StaffService {
  StaffService({required this.apiClient});

  final ApiClient apiClient;

  static const String _endpoint = '/users';

  Future<Result<UsersPageDto>> fetchUsers(int page) async {
    final result = await apiClient.get(_endpoint, query: {'page': page});

    return switch (result) {
      Success<ApiResponse>(:final data) =>
        data.isSuccessful
            ? _decode(data.body)
            : FailureResult<UsersPageDto>(failureForStatus(data.statusCode)),
      FailureResult<ApiResponse>(:final failure) => FailureResult<UsersPageDto>(
        failure,
      ),
    };
  }

  Result<UsersPageDto> _decode(dynamic body) {
    if (body is! Map<String, dynamic>) {
      return const FailureResult(UnexpectedFailure());
    }
    try {
      return Success(UsersPageDto.fromJson(body));
    } on Exception {
      return const FailureResult(UnexpectedFailure());
    }
  }
}
