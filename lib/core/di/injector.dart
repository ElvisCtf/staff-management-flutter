import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../../config/env.dart';
import '../network/api_client.dart';

/// Global service locator.
final GetIt sl = GetIt.instance;

/// Registers all app-wide dependencies.
///
/// [httpClient] is injectable so tests can supply a mock client; production
/// uses the default. Kept additive: feature phases register their
/// services/repositories/view-models here too.
void configureCoreDependencies({http.Client? httpClient}) {
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(
      httpClient: httpClient ?? http.Client(),
      baseUrl: Env.baseUrl,
      apiKey: Env.apiKey,
    ),
  );
}
