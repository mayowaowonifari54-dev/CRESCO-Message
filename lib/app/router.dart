import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
        return const Scaffold(
          body: Center(
            child: Text('CRESCO Message'),
          ),
        );
      },
    ),

    GoRoute(
      path: '/onboarding',
      builder: (BuildContext context, GoRouterState state) {
        return const Scaffold(
          body: Center(
            child: Text('Onboarding'),
          ),
        );
      },
    ),

    GoRoute(
      path: '/auth',
      builder: (BuildContext context, GoRouterState state) {
        return const Scaffold(
          body: Center(
            child: Text('Authentication'),
          ),
        );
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