import 'package:flutter/foundation.dart';
import '../models/safety_models.dart';

class SafetyStore extends ChangeNotifier {
  SafetyStore._();
  static final SafetyStore instance = SafetyStore._();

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

  List<SafetyContact> get contacts => List.unmodifiable(_contacts);
  List<SafetyReport> get reports => List.unmodifiable(_reports);
  List<SafetyAppeal> get appeals => List.unmodifiable(_appeals);

  List<SafetyContact> get blockedContacts =>
      _contacts.where((c) => c.blocked).toList(growable: false);

  SafetyContact? findContact(String id) {
    for (final contact in _contacts) {
      if (contact.id == id) return contact;
    }
    return null;
  }

  void setAllowUnknownContacts(bool value) {
    allowUnknownContacts = value;
    notifyListeners();
  }

  void setAllowGroupInvites(bool value) {
    allowGroupInvites = value;
    notifyListeners();
  }

  void setShowSafetyWarnings(bool value) {
    showSafetyWarnings = value;
    notifyListeners();
  }

  void setGuardianControlsEnabled(bool value) {
    guardianControlsEnabled = value;
    notifyListeners();
  }

  void blockContact(String id) => _update(id, (c) => c.copyWith(blocked: true));
  void unblockContact(String id) => _update(id, (c) => c.copyWith(blocked: false));
  void restrictContact(String id) => _update(id, (c) => c.copyWith(restricted: true));
  void allowContact(String id) => _update(id, (c) => c.copyWith(restricted: false));

  void _update(String id, SafetyContact Function(SafetyContact) update) {
    final index = _contacts.indexWhere((c) => c.id == id);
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
      SafetyAppeal(id: id, reason: reason, createdAt: DateTime.now()),
    );
    notifyListeners();
    return id;
  }
}
