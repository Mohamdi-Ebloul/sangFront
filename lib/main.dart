import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/services/api_service.dart';
import 'data/services/firebase_messaging_service.dart';
import 'firebase_options.dart';
import 'localization/app_localizations.dart';
import 'presentation/screens/hospital_aprox.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/register_screen.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/search_donors_screen.dart';
import 'presentation/screens/create_blood_request_screen.dart';
import 'presentation/screens/notifications_screen.dart';
import 'presentation/screens/profile_screen.dart';
import 'presentation/screens/edit_profile_screen.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/screens/donor_detail_screen.dart';
import 'presentation/cubits/auth_cubit.dart';
import 'presentation/cubits/donor_cubit.dart';
import 'presentation/cubits/blood_request_cubit.dart';
import 'presentation/cubits/blood_stock_cubit.dart';
import 'presentation/cubits/notification_cubit.dart';
import 'presentation/controllers/app_locale_controller.dart';
import 'utils/service_locator.dart';
import 'data/models/donor_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize service locator
  await setupServiceLocator();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final localeController = getIt<AppLocaleController>();

    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(
          create: (context) => getIt<AuthCubit>(),
        ),
        BlocProvider<DonorCubit>(
          create: (context) => getIt<DonorCubit>(),
        ),
        BlocProvider<BloodRequestCubit>(
          create: (context) => getIt<BloodRequestCubit>(),
        ),
        BlocProvider<BloodStockCubit>(
          create: (context) => getIt<BloodStockCubit>(),
        ),
       
        BlocProvider<NotificationCubit>(
  create: (context) => NotificationCubit(
    firebaseMessagingService: FirebaseMessagingService(),
    apiService: getIt<ApiService>(), // ← getIt au lieu de context.read
  ),
),
      ],
      child: AnimatedBuilder(
        animation: localeController,
        builder: (context, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Application de don de sang',
            locale: localeController.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: ThemeData(
              primarySwatch: Colors.red,
              useMaterial3: true,
              appBarTheme: const AppBarTheme(
                elevation: 0,
              ),
            ),
            home: const SplashScreen(),
            routes: {
              '/login': (context) => const LoginScreen(),
              '/register': (context) => const RegisterScreen(),
              '/home': (context) => const HomeScreen(),
              '/profile': (context) => const ProfileScreen(),
              '/edit_profile': (context) => const EditProfileScreen(),
              '/search_donors': (context) => const SearchDonorsScreen(),
              '/hospital_approx': (context) => const HospitalApproxScreen(),
              '/create_request': (context) => const CreateBloodRequestScreen(),
              '/notifications': (context) => const NotificationsScreen(),
            },
            onGenerateRoute: (settings) {
              if (settings.name == '/donor_detail') {
                final donor = settings.arguments as DonorModel;
                return MaterialPageRoute(
                  builder: (context) => DonorDetailScreen(donor: donor),
                );
              }
              return null;
            },
          );
        },
      ),
    );
  }
}
