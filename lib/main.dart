import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'navigation/main_navigator.dart';
import 'providers/theme_provider.dart';
import 'providers/auth_provider.dart';
import 'widgets/auth_wrapper.dart';
import 'widgets/animated_page_route.dart';
import 'widgets/premium_animations.dart';
// Navigation & Auth Flow
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/splash_screen.dart';
// Main App UI
import 'screens/home_onboard_screen.dart';
import 'screens/mode_select_screen.dart';
import 'screens/lisa_chat_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/echo_guide_screen.dart';
import 'screens/doctors_screen.dart';
import 'themes/tesla_theme.dart';
import 'themes/light_theme.dart';
// import 'screens/calibration_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const EchoApp());
}

class EchoApp extends StatefulWidget {
  const EchoApp({super.key});

  @override
  State<EchoApp> createState() => _EchoAppState();
}

class _EchoAppState extends State<EchoApp> {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'ECHO Hearing Health',
            theme: LightTheme.light,
            darkTheme: TeslaTheme.dark,
            themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            initialRoute: '/splash',
            onGenerateRoute: (settings) {
              // Premium page transitions based on route
              switch (settings.name) {
                case '/splash':
                  return AnimatedPageRoute(
                    child: const SplashScreen(),
                    type: PageTransitionType.premiumFade,
                    customDuration: const Duration(milliseconds: 600),
                  );
                case '/auth':
                  return AnimatedPageRoute(
                    child: const AuthWrapper(),
                    type: PageTransitionType.premiumSlide,
                  );
                case '/onboarding':
                  return AnimatedPageRoute(
                    child: const OnboardingScreen(),
                    type: PageTransitionType.premiumSlide,
                  );
                case '/home_onboard':
                  return AnimatedPageRoute(
                    child: const HomeOnboardScreen(),
                    type: PageTransitionType.premiumFade,
                  );
                case '/login':
                  return AnimatedPageRoute(
                    child: const LoginScreen(),
                    type: PageTransitionType.slideUp,
                  );
                case '/signup':
                  return AnimatedPageRoute(
                    child: const SignupScreen(),
                    type: PageTransitionType.slideUp,
                  );
                case '/forgot-password':
                  return AnimatedPageRoute(
                    child: const ForgotPasswordScreen(),
                    type: PageTransitionType.slideUp,
                  );
                case '/main':
                  return AnimatedPageRoute(
                    child: const MainNavigator(),
                    type: PageTransitionType.premiumScale,
                  );
                case '/lisa':
                  return AnimatedPageRoute(
                    child: const LisaChatScreen(),
                    type: PageTransitionType.slideRight,
                  );
                case '/mode_select':
                  return AnimatedPageRoute(
                    child: const ModeSelectScreen(),
                    type: PageTransitionType.premiumSlide,
                  );
                case '/quiz':
                  return AnimatedPageRoute(
                    child: QuizScreen(mode: settings.arguments as String? ?? 'clinic'),
                    type: PageTransitionType.slideUp,
                  );
                case '/echo_guide':
                  return AnimatedPageRoute(
                    child: const EchoGuideScreen(),
                    type: PageTransitionType.slideRight,
                  );
                case '/doctors':
                  return AnimatedPageRoute(
                    child: const DoctorsScreen(),
                    type: PageTransitionType.slideRight,
                  );
                default:
                  return AnimatedPageRoute(
                    child: const SplashScreen(),
                    type: PageTransitionType.premiumFade,
                  );
              }
            },
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}

