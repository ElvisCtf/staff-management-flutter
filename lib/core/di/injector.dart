import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../../config/env.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/staff_repository.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/staff_service.dart';
import '../network/api_client.dart';
import '../session/session_store.dart';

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
  sl.registerLazySingleton<SessionStore>(SessionStore.new);
}

/// Login feature registrations (auth service + repository).
void configureAuthDependencies() {
  sl.registerLazySingleton<AuthService>(
    () => AuthService(apiClient: sl<ApiClient>()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      service: sl<AuthService>(),
      sessionSink: sl<SessionStore>(),
    ),
  );
}

/// Staff Directory feature registrations (staff service + repository).
void configureStaffDependencies() {
  sl.registerLazySingleton<StaffService>(
    () => StaffService(apiClient: sl<ApiClient>()),
  );
  sl.registerLazySingleton<StaffRepository>(
    () => StaffRepositoryImpl(service: sl<StaffService>()),
  );
}
