/// Raw request DTO for `POST /login`.
class LoginRequest {
  const LoginRequest({required this.email, required this.password});

  final String email;
  final String password;

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
      };
}

/// Raw response DTO for `POST /login`.
class LoginResponseDto {
  const LoginResponseDto({required this.token});

  final String token;

  factory LoginResponseDto.fromJson(Map<String, dynamic> json) =>
      LoginResponseDto(
        token: (json['token'] as String?) ?? '',
      );
}
