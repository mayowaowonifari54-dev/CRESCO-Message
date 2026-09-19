import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_intro_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_privacy_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_safety_screen.dart';
import '../features/onboarding/presentation/screens/welcome_screen.dart';

import '../features/auth/presentation/screens/auth_screen.dart';
import '../features/auth/presentation/screens/email_signup_screen.dart';
import '../features/auth/presentation/screens/email_verification_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/auth/presentation/screens/phone_signup_screen.dart';
import '../features/auth/presentation/screens/account_setup_screen.dart';

/// Central navigation configuration for CRESCO Message.
///
/// Routes are defined here so navigation remains centralized and predictable.
final GoRouter crescoRouter = GoRouter(
  initialLocation: '/',

  routes: <RouteBase>[
    // -------------------------------------------------------------------------
    // SPLASH
    // -------------------------------------------------------------------------

    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) {
        return const OnboardingScreen();
      },
    ),

    // -------------------------------------------------------------------------
    // WELCOME
    // -------------------------------------------------------------------------

    GoRoute(
      path: '/welcome',
      builder: (BuildContext context, GoRouterState state) {
        return const WelcomeScreen();
      },
    ),

    // -------------------------------------------------------------------------
    // ONBOARDING
    // -------------------------------------------------------------------------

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

    // -------------------------------------------------------------------------
    // AUTHENTICATION
    // -------------------------------------------------------------------------

    GoRoute(
      path: '/auth',
      builder: (BuildContext context, GoRouterState state) {
        return const AuthScreen();
      },
      routes: <RouteBase>[
        // Email signup
        GoRoute(
          path: 'signup/email',
          builder: (BuildContext context, GoRouterState state) {
            return const EmailSignupScreen();
          },
        ),

        // Email verification
        GoRoute(
          path: 'signup/email/verification',
          builder: (BuildContext context, GoRouterState state) {
            return const EmailVerificationScreen();
          },
        ),

        // Phone signup
        GoRoute(
          path: 'signup/phone',
          builder: (BuildContext context, GoRouterState state) {
            return const PhoneSignupScreen();
          },
        ),

        // CRESCO account setup
        GoRoute(
          path: 'account-setup',
          builder: (BuildContext context, GoRouterState state) {
            return const AccountSetupScreen();
          },
        ),

        // Existing login screen
        GoRoute(
          path: 'login',
          builder: (BuildContext context, GoRouterState state) {
            return const LoginScreen();
          },
        ),

        // Kept temporarily until the passwordless login/recovery flow
        // is redesigned.
        GoRoute(
          path: 'forgot-password',
          builder: (BuildContext context, GoRouterState state) {
            return const ForgotPasswordScreen();
          },
        ),
      ],
    ),

    // -------------------------------------------------------------------------
    // MAIN APP PLACEHOLDERS
    // -------------------------------------------------------------------------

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