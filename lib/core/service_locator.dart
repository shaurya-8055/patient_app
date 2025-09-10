import 'package:get_it/get_it.dart';
import 'package:get_it/get_it.dart';

import '../database/local_database.dart';
import '../repositories/patient_profile_repository.dart';
import '../repositories/supabase_patient_profile_repository.dart';
import '../repositories/offline_patient_profile_repository.dart';
import '../repositories/offline_appointment_repository.dart';
import '../services/supabase_auth_service.dart';
import '../services/supabase_storage_service.dart';
import '../services/supabase_functions_service.dart';
import '../services/connectivity_service.dart';
import '../services/sync_service.dart';
import '../services/image_upload_service.dart';
import '../services/supabase_patient_profile_service.dart'; // Updated import
import '../utils/network_utils.dart';
import '../providers/auth_provider.dart';
import '../providers/patient_profile_provider.dart';
import '../providers/language_provider.dart';

/// Service locator for dependency injection
/// This allows for easy testing and swapping of implementations
final GetIt serviceLocator = GetIt.instance;

/// Initialize all services and dependencies
Future<void> initializeServiceLocator() async {
  // Database
  serviceLocator.registerLazySingleton<LocalDatabase>(() => LocalDatabase());

  // Core Services
  serviceLocator.registerLazySingleton<NetworkUtils>(() => NetworkUtils());
  serviceLocator.registerLazySingleton<ConnectivityService>(
    () => ConnectivityService(),
  );
  serviceLocator.registerLazySingleton<SyncService>(() => SyncService());

  // Supabase Services
  serviceLocator.registerLazySingleton<SupabaseStorageService>(
    () => SupabaseStorageService(),
  );
  serviceLocator.registerLazySingleton<SupabaseFunctionsService>(
    () => SupabaseFunctionsService(),
  );
  serviceLocator.registerLazySingleton<PatientProfileService>(
    () => PatientProfileService(), // Updated to use Supabase version
  );

  // Repositories (Offline-first implementations)
  serviceLocator.registerLazySingleton<PatientProfileRepository>(
    () => OfflinePatientProfileRepository(),
  );
  serviceLocator.registerLazySingleton<AppointmentRepository>(
    () => OfflineAppointmentRepository(),
  );

  // Other Services
  serviceLocator.registerLazySingleton<ImageUploadService>(
    () => ImageUploadService(),
  );

  // Providers (as singletons for state management)
  serviceLocator.registerLazySingleton<AuthProvider>(() => AuthProvider());
  serviceLocator.registerLazySingleton<PatientProfileProvider>(
    () => PatientProfileProvider(),
  );
  serviceLocator.registerLazySingleton<LanguageProvider>(
    () => LanguageProvider(),
  );

  // Initialize core services first
  await serviceLocator<ConnectivityService>().initialize();
  await serviceLocator<SyncService>().initialize();

  // Initialize providers
  await serviceLocator<AuthProvider>().initialize();
  await serviceLocator<LanguageProvider>().initializeLanguage();
}

/// Reset service locator (useful for testing)
Future<void> resetServiceLocator() async {
  await serviceLocator.reset();
}

/// Get a service from the locator
T getService<T extends Object>() {
  return serviceLocator<T>();
}