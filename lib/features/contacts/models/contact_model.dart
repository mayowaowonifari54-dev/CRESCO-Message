import 'package:cloud_firestore/cloud_firestore.dart';

class CrescoContact {
  const CrescoContact({
    required this.uid,
    required this.displayName,
    required this.crescoId,
    required this.relationship,
    required this.isBlocked,
    required this.isTrusted,
    required this.isOfficial,
  });

  final String uid;
  final String displayName;
  final String crescoId;
  final String relationship;
  final bool isBlocked;
  final bool isTrusted;
  final bool isOfficial;

  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'.toUpperCase();
  }

  factory CrescoContact.fromDocument(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return CrescoContact(
      uid: (data['uid'] ?? doc.id).toString(),
      displayName: (data['displayName'] ?? 'CRESCO User').toString(),
      crescoId: (data['crescoId'] ?? '').toString(),
      relationship: (data['relationship'] ?? 'Friend').toString(),
      isBlocked: data['isBlocked'] == true,
      isTrusted: data['isTrusted'] == true,
      isOfficial: data['isOfficial'] == true,
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'displayName': displayName,
        'crescoId': crescoId,
        'relationship': relationship,
        'isBlocked': isBlocked,
        'isTrusted': isTrusted,
        'isOfficial': isOfficial,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
