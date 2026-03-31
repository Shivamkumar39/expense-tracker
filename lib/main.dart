// import 'package:flutter/services.dart';
// import 'package:google_mobile_ads/google_mobile_ads.dart';

// import '../core/app_export.dart';
// import '../widgets/custom_error_widget.dart';
// import './routes/app_routes.dart';
// import './services/supabase_service.dart';

// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();

//   // Initialize Supabase
//   try {
//     await SupabaseService.initialize();
//   } catch (e) {
//     debugPrint('Failed to initialize Supabase: $e');
//   }

//   // Initialize AdMob
//   await MobileAds.instance.initialize();

//   bool hasShownError = false;

//   // Custom error handling
//   ErrorWidget.builder = (FlutterErrorDetails details) {
//     if (!hasShownError) {
//       hasShownError = true;

//       Future.delayed(const Duration(seconds: 5), () {
//         hasShownError = false;
//       });

//       return CustomErrorWidget(errorDetails: details);
//     }

//     return const SizedBox.shrink();
//   };

//   // Lock orientation
//   await SystemChrome.setPreferredOrientations([
//     DeviceOrientation.portraitUp,
//   ]);

//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Sizer(
//       builder: (context, orientation, screenType) {
//         return MaterialApp(
//           title: 'expensetracker',
//           theme: AppTheme.lightTheme,
//           darkTheme: AppTheme.darkTheme,
//           themeMode: ThemeMode.light,
//           debugShowCheckedModeBanner: false,
//           routes: AppRoutes.routes,
//           initialRoute: AppRoutes.initial,
//           builder: (context, child) {
//             return MediaQuery(
//               data: MediaQuery.of(
//                 context,
//               ).copyWith(textScaler: const TextScaler.linear(1.0)),
//               child: child!,
//             );
//           },
//         );
//       },
//     );
//   }
// }

import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'core/app_export.dart';
import 'routes/app_routes.dart';
import 'widgets/custom_error_widget.dart';
import 'services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = await _loadEnvConfig();

  try {
    await SupabaseService.initialize(
      supabaseUrl: config['SUPABASE_URL'] as String? ?? '',
      supabaseAnonKey: config['SUPABASE_ANON_KEY'] as String? ?? '',
      debugDemoEmail: config['DEBUG_DEMO_EMAIL'] as String? ?? '',
      debugDemoPassword: config['DEBUG_DEMO_PASSWORD'] as String? ?? '',
    );
  } catch (e) {
    debugPrint('Failed to initialize Supabase: $e');
    runApp(_InitializationErrorApp(
      errorMessage: 'App configuration is invalid. Please check env.json.',
    ));
    return;
  }

   await MobileAds.instance.initialize();

  bool hasShownError = false;

  ErrorWidget.builder = (FlutterErrorDetails details) {
    if (!hasShownError) {
      hasShownError = true;

      Future.delayed(const Duration(seconds: 5), () {
        hasShownError = false;
      });

      return CustomErrorWidget(errorDetails: details);
    }

    return const SizedBox.shrink();
  };

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  runApp(const MyApp());
}

Future<Map<String, dynamic>> _loadEnvConfig() async {
  final raw = await rootBundle.loadString('env.json');
  return jsonDecode(raw) as Map<String, dynamic>;
}

class _InitializationErrorApp extends StatelessWidget {
  const _InitializationErrorApp({required this.errorMessage});

  final String errorMessage;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, screenType) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'expensetracker',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.light,
          initialRoute: AppRoutes.initial,
          routes: AppRoutes.routes,
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.0)),
              child: child ?? const SizedBox.shrink(),
            );
          },
        );
      },
    );
  }
}

