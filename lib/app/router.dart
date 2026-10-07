import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/services/app_auth_state.dart';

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
import '../features/auth/presentation/screens/account_complete_screen.dart';
import '../features/auth/presentation/screens/phone_verification_screen.dart';
import '../features/auth/presentation/screens/google_sign_in_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/contacts/presentation/screens/contacts_screen.dart';
import '../features/discover/presentation/screens/discover_screen.dart';
import '../features/discover/presentation/screens/discover_channel_screen.dart';

/// Central navigation configuration for CRESCO Message.
///
/// Routes are defined here so navigation remains centralized and predictable.
final GoRouter crescoRouter = GoRouter(
  initialLocation: '/',

  // Re-evaluate redirects whenever authentication/profile state changes.
  refreshListenable: AppAuthState.instance,

  // ---------------------------------------------------------------------------
  // AUTHENTICATION / PROFILE STATE REDIRECT
  // ---------------------------------------------------------------------------

  redirect: (BuildContext context, GoRouterState state) {
    final authState = AppAuthState.instance;
    final location = state.uri.path;

    // Firebase is still restoring/checking the authentication session.
    // Do not redirect while the state is unknown.
    if (authState.isLoading) {
      return null;
    }

    final isMainAppRoute =
        location == '/home' ||
        location == '/chats' ||
        location == '/contacts' ||
        location.startsWith('/discover') ||
        location == '/emergency' ||
        location == '/profile';

    final isAuthRoute = location.startsWith('/auth');

    // -------------------------------------------------------------------------
    // SIGNED OUT
    // -------------------------------------------------------------------------

    // A signed-out user cannot access the main application.
    if (authState.isSignedOut && isMainAppRoute) {
      return '/auth';
    }

    // -------------------------------------------------------------------------
    // PROFILE COMPLETE
    // -------------------------------------------------------------------------

    // A user who already has a completed CRESCO profile does not need to
    // go through authentication/account setup again.
    if (authState.isProfileComplete && isAuthRoute) {
      return '/home';
    }

    // -------------------------------------------------------------------------
    // PROFILE INCOMPLETE
    // -------------------------------------------------------------------------

    // A signed-in user whose CRESCO profile is incomplete must complete
    // account setup before entering the main application.
    if (authState.isProfileIncomplete && isMainAppRoute) {
      return '/auth/account-setup';
    }

    // No redirect required.
    return null;
  },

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
        // ---------------------------------------------------------------------
        // EMAIL SIGNUP
        // ---------------------------------------------------------------------

        GoRoute(
          path: 'signup/email',
          builder: (BuildContext context, GoRouterState state) {
            return const EmailSignupScreen();
          },
        ),

        // ---------------------------------------------------------------------
        // EMAIL VERIFICATION
        // ---------------------------------------------------------------------

        GoRoute(
          path: 'signup/email/verification',
          builder: (BuildContext context, GoRouterState state) {
            return const EmailVerificationScreen();
          },
        ),

        // ---------------------------------------------------------------------
        // PHONE SIGNUP
        // ---------------------------------------------------------------------

        GoRoute(
          path: 'signup/phone',
          builder: (BuildContext context, GoRouterState state) {
            return const PhoneSignupScreen();
          },
        ),

        // ---------------------------------------------------------------------
        // PHONE VERIFICATION
        // ---------------------------------------------------------------------

        GoRoute(
          path: 'signup/phone/verification',
          builder: (BuildContext context, GoRouterState state) {
            final verificationData =
                state.extra as PhoneVerificationData?;

            if (verificationData == null) {
              return const Scaffold(
                body: Center(
                  child: Text(
                    'Phone verification session could not be loaded.',
                  ),
                ),
              );
            }

            return PhoneVerificationScreen(
              verificationData: verificationData,
            );
          },
        ),

        // ---------------------------------------------------------------------
        // GOOGLE SIGNUP
        // ---------------------------------------------------------------------

        GoRoute(
          path: 'signup/google',
          builder: (BuildContext context, GoRouterState state) {
            return const GoogleSignInScreen();
          },
        ),

        // ---------------------------------------------------------------------
        // CRESCO ACCOUNT SETUP
        // ---------------------------------------------------------------------

        GoRoute(
          path: 'account-setup',
          builder: (BuildContext context, GoRouterState state) {
            return const AccountSetupScreen();
          },
        ),

        // ---------------------------------------------------------------------
        // ACCOUNT COMPLETE
        // ---------------------------------------------------------------------

        GoRoute(
          path: 'account-complete',
          builder: (BuildContext context, GoRouterState state) {
            final crescoId = state.extra as String?;

            if (crescoId == null || crescoId.isEmpty) {
              return const Scaffold(
                body: Center(
                  child: Text(
                    'CRESCO ID could not be loaded.',
                  ),
                ),
              );
            }

            return AccountCompleteScreen(
              crescoId: crescoId,
            );
          },
        ),

        // ---------------------------------------------------------------------
        // LOGIN
        // ---------------------------------------------------------------------

        GoRoute(
          path: 'login',
          builder: (BuildContext context, GoRouterState state) {
            return const LoginScreen();
          },
        ),

        // ---------------------------------------------------------------------
        // FORGOT PASSWORD
        // ---------------------------------------------------------------------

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
  path: '/home',
  builder: (BuildContext context, GoRouterState state) {
    return const HomeScreen();
  },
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
    return const ContactsScreen();
  },
),

    GoRoute(
  path: '/discover',
  builder: (BuildContext context, GoRouterState state) {
    return const DiscoverScreen();
  },
),
 
   GoRoute(
  path: '/discover/channel/:channelId',
  builder: (BuildContext context, GoRouterState state) {
    final channelId = state.pathParameters['channelId'];

    if (channelId == null || channelId.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text('Discover channel could not be loaded.'),
        ),
      );
    }

    return DiscoverChannelScreen(
      channelId: channelId,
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