
import 'package:flutter/foundation.dart';

import '../models/safety_models.dart';

class SafetyStore extends ChangeNotifier {
  SafetyStore._();

  static final SafetyStore instance = SafetyStore._();

  // Temporary sample contacts. Real contacts must be registered by the
  // Contacts or Chats feature using their stable contact IDs.
  final List<SafetyContact> _contacts = [
    const SafetyContact(
      id: 'alex',
      name: 'Alex',
      initials: 'A',
      trustLevel: TrustLevel.trusted,
      relationship: 'Friend',
    ),
    const SafetyContact(
      id: 'mom',
      name: 'Mom',
      initials: 'M',
      trustLevel: TrustLevel.trusted,
      relationship: 'Family',
    ),
    const SafetyContact(
      id: 'unknown-1',
      name: 'Unknown account',
      initials: '?',
      trustLevel: TrustLevel.unknown,
    ),
    const SafetyContact(
      id: 'suspicious-1',
      name: 'Unverified account',
      initials: 'U',
      trustLevel: TrustLevel.suspicious,
    ),
  ];

  final List<SafetyReport> _reports = [];
  final List<SafetyAppeal> _appeals = [];

  bool allowUnknownContacts = true;
  bool allowGroupInvites = true;
  bool showSafetyWarnings = true;
  bool guardianControlsEnabled = false;

  List<SafetyContact> get contacts =>
      List.unmodifiable(_contacts);

  List<SafetyReport> get reports =>
      List.unmodifiable(_reports);

  List<SafetyAppeal> get appeals =>
      List.unmodifiable(_appeals);

  List<SafetyContact> get blockedContacts =>
      List.unmodifiable(
        _contacts.where((contact) => contact.blocked),
      );

  List<SafetyContact> get restrictedContacts =>
      List.unmodifiable(
        _contacts.where((contact) => contact.restricted),
      );

  SafetyContact? findContact(String id) {
    for (final contact in _contacts) {
      if (contact.id == id) return contact;
    }
    return null;
  }

  /// Registers a contact from the Chats or Contacts feature.
  ///
  /// Existing block and restriction flags are preserved when the contact's
  /// display information is refreshed.
  void registerContact(SafetyContact contact) {
    final index = _contacts.indexWhere(
      (existing) => existing.id == contact.id,
    );

    if (index == -1) {
      _contacts.add(contact);
    } else {
      final existing = _contacts[index];

      _contacts[index] = contact.copyWith(
        blocked: existing.blocked,
        restricted: existing.restricted,
      );
    }

    notifyListeners();
  }

  void removeContact(String id) {
    final previousLength = _contacts.length;

    _contacts.removeWhere(
      (contact) => contact.id == id,
    );

    if (_contacts.length != previousLength) {
      notifyListeners();
    }
  }

  void setAllowUnknownContacts(bool value) {
    if (allowUnknownContacts == value) return;

    allowUnknownContacts = value;
    notifyListeners();
  }

  void setAllowGroupInvites(bool value) {
    if (allowGroupInvites == value) return;

    allowGroupInvites = value;
    notifyListeners();
  }

  void setShowSafetyWarnings(bool value) {
    if (showSafetyWarnings == value) return;

    showSafetyWarnings = value;
    notifyListeners();
  }

  void setGuardianControlsEnabled(bool value) {
    if (guardianControlsEnabled == value) return;

    guardianControlsEnabled = value;
    notifyListeners();
  }

  // Shared in-memory block state.
  // The chat/contact service must also persist the block and use the same ID.

  void blockContact(String id) {
    setContactBlocked(id, true);
  }

  void unblockContact(String id) {
    setContactBlocked(id, false);
  }

  void setContactBlocked(String id, bool blocked) {
    _update(
      id,
      (contact) => contact.copyWith(blocked: blocked),
    );
  }

  void restrictContact(String id) {
    _update(
      id,
      (contact) => contact.copyWith(restricted: true),
    );
  }

  void allowContact(String id) {
    _update(
      id,
      (contact) => contact.copyWith(restricted: false),
    );
  }

  void _update(
    String id,
    SafetyContact Function(SafetyContact) update,
  ) {
    final index = _contacts.indexWhere(
      (contact) => contact.id == id,
    );

    if (index == -1) return;

    _contacts[index] = update(_contacts[index]);
    notifyListeners();
  }

  String submitReport({
    required String contactId,
    required String contactName,
    required ReportReason reason,
    String? details,
  }) {
    final id = 'RPT-${DateTime.now().millisecondsSinceEpoch}';

    _reports.insert(
      0,
      SafetyReport(
        id: id,
        contactId: contactId,
        contactName: contactName,
        reason: reason,
        createdAt: DateTime.now(),
        details: details,
      ),
    );

    notifyListeners();
    return id;
  }

  String submitAppeal(String reason) {
    final id = 'APL-${DateTime.now().millisecondsSinceEpoch}';

    _appeals.insert(
      0,
      SafetyAppeal(
        id: id,
        reason: reason,
        createdAt: DateTime.now(),
      ),
    );

    notifyListeners();
    return id;
  }
}
