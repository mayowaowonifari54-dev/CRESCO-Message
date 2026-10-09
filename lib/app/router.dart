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
import '../features/chats/presentation/screens/chat_screen.dart';
import '../features/chats/presentation/screens/chats_screen.dart';
import '../features/contacts/presentation/contacts_screen.dart';
import '../features/discover/presentation/screens/discover_screen.dart';
import '../features/discover/presentation/screens/discover_channel_screen.dart';
import '../features/safety/presentation/screens/safety_appeal_screen.dart';
import '../features/safety/presentation/screens/safety_contact_screen.dart';
import '../features/safety/presentation/screens/safety_screen.dart';
import '../features/safety/presentation/screens/report_screen.dart';
import '../features/safety/presentation/screens/blocked_accounts_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/profile/presentation/screens/settings_screen.dart';
import '../features/profile/presentation/screens/language_screen.dart';
import '../features/profile/presentation/screens/placeholder_profile_settings_screen.dart';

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
        location == '/contacts' ||
        location.startsWith('/chats') ||
        location.startsWith('/discover') ||
        location.startsWith('/safety') ||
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
    return const ChatsScreen();
  },
),

    GoRoute(
  path: '/chats',
  builder: (BuildContext context, GoRouterState state) {
    return const ChatsScreen();
  },
),

    GoRoute(
  path: '/chats/:contactUid',
  builder: (BuildContext context, GoRouterState state) {
    final contactUid = state.pathParameters['contactUid'];

    if (contactUid == null || contactUid.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text('Chat contact could not be loaded.'),
        ),
      );
    }

    return ChatScreen(contactUid: contactUid);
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
  path: '/safety',
  builder: (BuildContext context, GoRouterState state) {
    return const SafetyScreen();
  },
),

GoRoute(
  path: '/safety/contact/:contactId',
  builder: (BuildContext context, GoRouterState state) {
    final contactId = state.pathParameters['contactId'];

    if (contactId == null || contactId.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text('Safety contact could not be loaded.'),
        ),
      );
    }

    return SafetyContactScreen(
      contactId: contactId,
    );
  },
),

GoRoute(
  path: '/safety/report/:contactId',
  builder: (BuildContext context, GoRouterState state) {
    final contactId = state.pathParameters['contactId'];

    if (contactId == null || contactId.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text('Report target could not be loaded.'),
        ),
      );
    }

    return ReportScreen(
      contactId: contactId,
      contactName: state.extra as String? ?? 'Account',
    );
  },
),

GoRoute(
  path: '/safety/blocked',
  builder: (BuildContext context, GoRouterState state) {
    return const BlockedAccountsScreen();
  },
),

GoRoute(
  path: '/safety/appeal',
  builder: (BuildContext context, GoRouterState state) {
    return const SafetyAppealScreen();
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
    return const ProfileScreen();
  },
  routes: <RouteBase>[
    GoRoute(
      path: 'settings',
      builder: (BuildContext context, GoRouterState state) {
        return const SettingsScreen();
      },
    ),
    GoRoute(
      path: 'language',
      builder: (BuildContext context, GoRouterState state) {
        return const LanguageScreen();
      },
    ),
    GoRoute(
      path: 'cresco-id',
      builder: (BuildContext context, GoRouterState state) {
        return const PlaceholderProfileSettingsScreen(
          title: 'CRESCO ID',
          description: 'Your CRESCO ID is your permanent communication identity. It is not a password and must never be enough to access your account.',
          icon: Icons.badge_outlined,
        );
      },
    ),
    GoRoute(
      path: 'devices',
      builder: (BuildContext context, GoRouterState state) {
        return const PlaceholderProfileSettingsScreen(
          title: 'Devices',
          description: 'Authorized-device management is reserved for the secure device-identity phase. The route is intentionally present so the product structure does not need to change later.',
          icon: Icons.devices_outlined,
        );
      },
    ),
    GoRoute(
      path: 'security',
      builder: (BuildContext context, GoRouterState state) {
        return const PlaceholderProfileSettingsScreen(
          title: 'Sign-in & recovery',
          description: 'CRESCO uses passwordless authentication. Account recovery will use the verified sign-in methods and secure device authorization rather than a CRESCO password.',
          icon: Icons.lock_outline_rounded,
        );
      },
    ),
    GoRoute(
      path: 'privacy',
      builder: (BuildContext context, GoRouterState state) {
        return const PlaceholderProfileSettingsScreen(
          title: 'Privacy Center',
          description: 'Privacy controls will cover who can contact you, who can find you, phone-number visibility, signed-in devices and the information CRESCO stores.',
          icon: Icons.privacy_tip_outlined,
        );
      },
    ),
    GoRoute(
      path: 'appearance',
      builder: (BuildContext context, GoRouterState state) {
        return const PlaceholderProfileSettingsScreen(
          title: 'Appearance',
          description: 'Theme and display preferences will be connected to the app-wide theme controller in the next integration step.',
          icon: Icons.palette_outlined,
        );
      },
    ),
    GoRoute(
      path: 'family',
      builder: (BuildContext context, GoRouterState state) {
        return const PlaceholderProfileSettingsScreen(
          title: 'Family & Guardian',
          description: 'Protected guardian relationships and age-aware controls will connect to the CRESCO Family system.',
          icon: Icons.family_restroom_outlined,
        );
      },
    ),
  ],
),
  ],
);