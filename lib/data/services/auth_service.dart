import '../../core/network/api_client.dart';
import '../../core/result/failure.dart';
import '../../core/result/result.dart';
import '../models/login_models.dart';

/// Thin wrapper over the login endpoint.
///
/// Translates transport results + HTTP status codes into a `Result<DTO>`;
/// never throws. DTO -> domain mapping is the repository's job.
class AuthService {
  AuthService({required this.apiClient});

  final ApiClient apiClient;

  static const String _endpoint = '/login';

  Future<Result<LoginResponseDto>> login(LoginRequest request) async {
    final result = await apiClient.post(
      _endpoint,
      body: request.toJson(),
      query: const {'delay': '5'},
    );

    return switch (result) {
      Success<ApiResponse>(:final data) =>
        data.isSuccessful
            ? _decode(data.body)
            : FailureResult<LoginResponseDto>(
                failureForStatus(data.statusCode),
              ),
      FailureResult<ApiResponse>(:final failure) =>
        FailureResult<LoginResponseDto>(failure),
    };
  }

  Result<LoginResponseDto> _decode(dynamic body) {
    if (body is! Map<String, dynamic>) {
      return const FailureResult(UnexpectedFailure());
    }
    try {
      return Success(LoginResponseDto.fromJson(body));
    } on Exception {
      return const FailureResult(UnexpectedFailure());
    }
  }
}
