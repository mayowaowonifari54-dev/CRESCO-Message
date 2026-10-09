# CRESCO Message Safety Feature

Copy the `lib/features/safety` folder into the project's `lib/features` directory.

Included:
- Safety Center
- Trust Intelligence
- Safety Engine
- Allow / Warn / Restrict
- Block / unblock
- Restrict / allow
- Report flow and report history
- Blocked accounts
- Safety settings
- Guardian safety-control flag
- Appeals

Required router imports:
```dart
import '../features/safety/presentation/screens/safety_screen.dart';
import '../features/safety/presentation/screens/safety_contact_screen.dart';
import '../features/safety/presentation/screens/report_screen.dart';
import '../features/safety/presentation/screens/blocked_accounts_screen.dart';
import '../features/safety/presentation/screens/safety_appeal_screen.dart';
```

Required routes:
```dart
GoRoute(
  path: '/safety',
  builder: (context, state) => const SafetyScreen(),
),
GoRoute(
  path: '/safety/contact/:contactId',
  builder: (context, state) => SafetyContactScreen(
    contactId: state.pathParameters['contactId']!,
  ),
),
GoRoute(
  path: '/safety/report/:contactId',
  builder: (context, state) => ReportScreen(
    contactId: state.pathParameters['contactId']!,
    contactName: state.extra as String? ?? 'Account',
  ),
),
GoRoute(
  path: '/safety/blocked',
  builder: (context, state) => const BlockedAccountsScreen(),
),
GoRoute(
  path: '/safety/appeal',
  builder: (context, state) => const SafetyAppealScreen(),
),
```

`safety_screen.dart` expects the existing official brand component at:
`lib/core/widgets/cresco_brand.dart`

This is the local/prototype safety layer. It intentionally does not claim Firebase moderation or backend persistence yet.
