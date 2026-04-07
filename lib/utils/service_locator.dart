import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/services/api_service.dart';
import '../data/services/firebase_messaging_service.dart';
import '../presentation/cubits/auth_cubit.dart';
import '../presentation/cubits/blood_request_cubit.dart';
import '../presentation/cubits/blood_stock_cubit.dart';
import '../presentation/cubits/donor_cubit.dart';
import '../presentation/controllers/app_locale_controller.dart';
import '../presentation/cubits/notification_cubit.dart';

/// Service Locator for dependency injection
final getIt = GetIt.instance;

/// Initialize service locator with all dependencies
Future<void> setupServiceLocator() async {
  // Register SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(prefs);

  getIt.registerSingleton<AppLocaleController>(
    AppLocaleController(prefs: prefs),
  );

  // Register API Service
  final apiService = ApiService(prefs);
  getIt.registerSingleton<ApiService>(apiService);

  // Register Firebase Messaging Service
  final firebaseMessagingService = FirebaseMessagingService();
  getIt.registerSingleton<FirebaseMessagingService>(firebaseMessagingService);

  // Register Cubits
  getIt.registerSingleton<AuthCubit>(
    AuthCubit(
      apiService: getIt<ApiService>(),
      prefs: getIt<SharedPreferences>(),
    ),
  );

  getIt.registerSingleton<DonorCubit>(
    DonorCubit(
      apiService: getIt<ApiService>(),
      prefs: getIt<SharedPreferences>(),
    ),
  );

  getIt.registerSingleton<BloodRequestCubit>(
    BloodRequestCubit(apiService: getIt<ApiService>()),
  );

  getIt.registerSingleton<BloodStockCubit>(
    BloodStockCubit(apiService: getIt<ApiService>()),
  );

  getIt.registerSingleton<NotificationCubit>(
    NotificationCubit(
      firebaseMessagingService: getIt<FirebaseMessagingService>(), 
      apiService: getIt<ApiService>(),
    ),
  );
}
