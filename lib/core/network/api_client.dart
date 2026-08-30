import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../result/failure.dart';
import '../result/result.dart';

/// Decoded HTTP envelope returned by [ApiClient].
class ApiResponse {
  const ApiResponse({required this.statusCode, required this.body});

  final int statusCode;
  final dynamic body;

  bool get isSuccessful => statusCode >= 200 && statusCode < 300;
}

/// Thin, injectable HTTP wrapper:
///  - attaches common headers (content type + x-api-key),
///  - enforces a request timeout,
///  - maps *transport-level* errors (offline, DNS, socket, timeout) to
///    [NetworkFailure] so no raw exception ever escapes to callers.
///
/// Status-code interpretation (4xx vs 5xx) is left to callers via
/// [failureForStatus]; services decide what a given code means per endpoint.
class ApiClient {
  ApiClient({
    required this.httpClient,
    required this.baseUrl,
    required this.apiKey,
    this.timeout = const Duration(seconds: 15),
  });

  final http.Client httpClient;
  final String baseUrl;
  final String apiKey;
  final Duration timeout;

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final normalizedBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$normalizedBase$normalizedPath').replace(
      queryParameters: query?.map((k, v) => MapEntry(k, '$v')),
    );
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json; charset=utf-8',
        'Accept': 'application/json',
        if (apiKey.isNotEmpty) 'x-api-key': apiKey,
      };

  Future<Result<ApiResponse>> get(
    String path, {
    Map<String, dynamic>? query,
  }) =>
      _send(() => httpClient.get(_uri(path, query), headers: _headers));

  Future<Result<ApiResponse>> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
  }) =>
      _send(
        () => httpClient.post(
          _uri(path, query),
          headers: _headers,
          body: body == null ? null : jsonEncode(body),
        ),
      );

  Future<Result<ApiResponse>> _send(
    Future<http.Response> Function() request,
  ) async {
    try {
      final response = await request().timeout(timeout);
      return Success(
        ApiResponse(
          statusCode: response.statusCode,
          body: _decode(response.body),
        ),
      );
    } on TimeoutException {
      return const FailureResult(NetworkFailure());
    } on SocketException {
      return const FailureResult(NetworkFailure());
    } on HttpException {
      return const FailureResult(NetworkFailure());
    } on http.ClientException {
      return const FailureResult(NetworkFailure());
    } on FormatException {
      return const FailureResult(NetworkFailure());
    } catch (_) {
      return const FailureResult(UnexpectedFailure());
    }
  }

  dynamic _decode(String body) {
    if (body.isEmpty) return null;
    try {
      return jsonDecode(body);
    } on FormatException {
      return body;
    }
  }

  void dispose() => httpClient.close();
}

/// Maps an HTTP status code to the appropriate [Failure].
Failure failureForStatus(int statusCode) => switch (statusCode) {
      400 || 401 || 403 => const AuthFailure(),
      >= 500 => const ServerFailure(),
      _ => const UnexpectedFailure(),
    };
