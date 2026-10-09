import '../models/safety_models.dart';

class SafetyAssessment {
  const SafetyAssessment({required this.action, required this.summary});
  final SafetyAction action;
  final String summary;
}

class SafetyEngine {
  const SafetyEngine();

  SafetyAssessment assess({
    required TrustLevel trustLevel,
    required bool isBlocked,
    required bool isRestricted,
  }) {
    if (isBlocked) {
      return const SafetyAssessment(
        action: SafetyAction.restrict,
        summary: 'This account is blocked.',
      );
    }
    if (isRestricted) {
      return const SafetyAssessment(
        action: SafetyAction.restrict,
        summary: 'This account has restricted interaction.',
      );
    }

    switch (trustLevel) {
      case TrustLevel.trusted:
        return const SafetyAssessment(
          action: SafetyAction.allow,
          summary: 'This connection is trusted.',
        );
      case TrustLevel.known:
        return const SafetyAssessment(
          action: SafetyAction.allow,
          summary: 'This connection is known to you.',
        );
      case TrustLevel.unknown:
        return const SafetyAssessment(
          action: SafetyAction.warn,
          summary: 'This account is not yet known to you.',
        );
      case TrustLevel.suspicious:
        return const SafetyAssessment(
          action: SafetyAction.warn,
          summary: 'CRESCO detected signals that may deserve caution.',
        );
    }
  }
}
