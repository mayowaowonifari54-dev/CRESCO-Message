import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/contact_model.dart';

class ContactService {
  ContactService._();
  static final instance = ContactService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('You must be signed in.');
    return uid;
  }

  CollectionReference<Map<String, dynamic>> get _contacts =>
      _db.collection('users').doc(_uid).collection('contacts');

  Stream<List<CrescoContact>> watchContacts() {
    return _contacts.orderBy('displayName').snapshots().map(
          (snapshot) => snapshot.docs.map(CrescoContact.fromDocument).toList(),
        );
  }

  Stream<CrescoContact?> watchContact(String contactUid) {
    return _contacts.doc(contactUid).snapshots().map(
          (doc) => doc.exists ? CrescoContact.fromDocument(doc) : null,
        );
  }

  Future<CrescoContact?> findPublicProfileByCrescoId(String crescoId) async {
    final normalized = crescoId.trim().toUpperCase();
    if (normalized.isEmpty) return null;

    final snapshot = await _db
        .collection('cresco_public_profiles')
        .where('crescoId', isEqualTo: normalized)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    final data = snapshot.docs.first.data();
    final uid = (data['uid'] ?? '').toString();
    if (uid.isEmpty || uid == _uid) return null;

    return CrescoContact(
      uid: uid,
      displayName: (data['displayName'] ?? 'CRESCO User').toString(),
      crescoId: normalized,
      relationship: 'Friend',
      isBlocked: false,
      isTrusted: false,
      isOfficial: data['isOfficial'] == true,
    );
  }

  Future<void> addContactByCrescoId(String crescoId) async {
    final contact = await findPublicProfileByCrescoId(crescoId);
    if (contact == null) {
      throw StateError(
        'No CRESCO account was found for that ID. The person must have an active public CRESCO profile.',
      );
    }

    await _contacts.doc(contact.uid).set(
      contact.toMap(),
      SetOptions(merge: true),
    );
  }

  Future<void> setBlocked({
    required String contactUid,
    required bool blocked,
  }) async {
    await _contacts.doc(contactUid).set(
      {
        'uid': contactUid,
        'isBlocked': blocked,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> removeContact(String contactUid) async {
    await _contacts.doc(contactUid).delete();
  }

  Future<void> ensureCurrentUserPublicProfile() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final profile = await _db.collection('cresco_profiles').doc(user.uid).get();
    final data = profile.data();
    if (data == null) return;

    final crescoId = (data['crescoId'] ?? '').toString().trim().toUpperCase();
    final displayName = (data['displayName'] ?? user.displayName ?? 'CRESCO User').toString().trim();
    if (crescoId.isEmpty) return;

    await _db.collection('cresco_public_profiles').doc(user.uid).set(
      {
        'uid': user.uid,
        'crescoId': crescoId,
        'displayName': displayName.isEmpty ? 'CRESCO User' : displayName,
        'isOfficial': data['isOfficial'] == true,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}
