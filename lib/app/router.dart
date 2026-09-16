import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_intro_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_privacy_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_safety_screen.dart';
import '../features/auth/presentation/screens/auth_screen.dart';
import '../features/auth/presentation/screens/signup_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';

/// Central navigation configuration for CRESCO Message.
///
/// Routes are defined here so navigation remains centralized and predictable.
/// Feature screens will be connected as they are implemented.
final GoRouter crescoRouter = GoRouter(
  initialLocation: '/',

  routes: <RouteBase>[
    GoRoute(
  path: '/',
  builder: (BuildContext context, GoRouterState state) {
    return const OnboardingScreen();
  },
),

GoRoute(
  path: '/onboarding/intro',
  builder: (BuildContext context, GoRouterState state) {
    return const OnboardingIntroScreen();
  },
),

GoRoute(
  path: '/onboarding/privacy',
  builder: (BuildContext context, GoRouterState state) {
    return const OnboardingPrivacyScreen();
  },
),
GoRoute(
  path: '/onboarding/safety',
  builder: (BuildContext context, GoRouterState state) {
    return const OnboardingSafetyScreen();
  },
),

GoRoute(
  path: '/auth',
  builder: (BuildContext context, GoRouterState state) {
    return const AuthScreen();
  },
  routes: <RouteBase>[
    GoRoute(
      path: 'signup',
      builder: (BuildContext context, GoRouterState state) {
        return const SignupScreen();
      },
    ),
    GoRoute(
      path: 'login',
      builder: (BuildContext context, GoRouterState state) {
        return const LoginScreen();
      },
    ),
    GoRoute(
      path: 'forgot-password',
      builder: (BuildContext context, GoRouterState state) {
        return const ForgotPasswordScreen();
      },
    ),
  ],
),

    GoRoute(
      path: '/chats',
      builder: (BuildContext context, GoRouterState state) {
        return const Scaffold(
          body: Center(
            child: Text('Chats'),
          ),
        );
      },
    ),

    GoRoute(
      path: '/contacts',
      builder: (BuildContext context, GoRouterState state) {
        return const Scaffold(
          body: Center(
            child: Text('Contacts'),
          ),
        );
      },
    ),

    GoRoute(
      path: '/emergency',
      builder: (BuildContext context, GoRouterState state) {
        return const Scaffold(
          body: Center(
            child: Text('Emergency'),
          ),
        );
      },
    ),

    GoRoute(
      path: '/profile',
      builder: (BuildContext context, GoRouterState state) {
        return const Scaffold(
          body: Center(
            child: Text('Profile / Settings'),
          ),
        );
      },
    ),
  ],
);