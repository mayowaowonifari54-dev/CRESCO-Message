enum TrustLevel { trusted, known, unknown, suspicious }
enum SafetyAction { allow, warn, restrict }
enum ReportReason { spam, scam, harassment, impersonation, unsafeBehavior, childSafety, other }

class SafetyContact {
  const SafetyContact({
    required this.id,
    required this.name,
    required this.initials,
    required this.trustLevel,
    this.relationship,
    this.blocked = false,
    this.restricted = false,
  });

  final String id;
  final String name;
  final String initials;
  final TrustLevel trustLevel;
  final String? relationship;
  final bool blocked;
  final bool restricted;

  SafetyContact copyWith({
    TrustLevel? trustLevel,
    String? relationship,
    bool? blocked,
    bool? restricted,
  }) => SafetyContact(
        id: id,
        name: name,
        initials: initials,
        trustLevel: trustLevel ?? this.trustLevel,
        relationship: relationship ?? this.relationship,
        blocked: blocked ?? this.blocked,
        restricted: restricted ?? this.restricted,
      );
}

class SafetyReport {
  const SafetyReport({
    required this.id,
    required this.contactId,
    required this.contactName,
    required this.reason,
    required this.createdAt,
    this.status = 'Submitted',
    this.details,
  });

  final String id;
  final String contactId;
  final String contactName;
  final ReportReason reason;
  final DateTime createdAt;
  final String status;
  final String? details;
}

class SafetyAppeal {
  const SafetyAppeal({
    required this.id,
    required this.reason,
    required this.createdAt,
    this.status = 'Under review',
  });

  final String id;
  final String reason;
  final DateTime createdAt;
  final String status;
}
