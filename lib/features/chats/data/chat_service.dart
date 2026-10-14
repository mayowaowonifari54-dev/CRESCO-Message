import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../contacts/data/contact_service.dart';
import '../../contacts/models/contact_model.dart';
import '../models/chat_models.dart';

class ChatService {
  ChatService._();

  static final ChatService instance = ChatService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final ContactService _contacts = ContactService.instance;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('You must be signed in.');
    }
    return uid;
  }

  String chatIdFor(String otherUid) {
    if (otherUid.isEmpty || otherUid == _uid) {
      throw StateError('Invalid contact for this conversation.');
    }

    final ids = <String>[_uid, otherUid]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  DocumentReference<Map<String, dynamic>> _chatRef(String chatId) =>
      _db.collection('chats').doc(chatId);

  /// Creates the parent chat document before message reads or writes.
  /// Merge mode preserves last-message and unread-count fields already stored.
  Future<void> ensureChat(String otherUid) async {
    final chatId = chatIdFor(otherUid);
    final participants = <String>[_uid, otherUid]..sort();

    await _chatRef(chatId).set(
      {
        'participants': participants,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Stream<List<ChatSummary>> watchChats() {
    return _db
        .collection('chats')
        .where('participants', arrayContains: _uid)
        .snapshots()
        .asyncMap((snapshot) async {
      final results = <ChatSummary>[];

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final participants = List<String>.from(
          data['participants'] ?? const <String>[],
        );
        final otherUid = participants.firstWhere(
          (id) => id != _uid,
          orElse: () => '',
        );
        if (otherUid.isEmpty) continue;

        final contactDoc = await _db
            .collection('users')
            .doc(_uid)
            .collection('contacts')
            .doc(otherUid)
            .get();

        if (!contactDoc.exists) continue;

        final contact = CrescoContact.fromDocument(contactDoc);
        final unreadMap = Map<String, dynamic>.from(
          data['unreadCount'] ?? <String, dynamic>{},
        );
        final timestamp = data['lastMessageAt'];

        results.add(
          ChatSummary(
            chatId: doc.id,
            contactUid: contact.uid,
            contactName: contact.displayName,
            contactCrescoId: contact.crescoId,
            lastMessage: (data['lastMessage'] ?? '').toString(),
            lastMessageAt:
                timestamp is Timestamp ? timestamp.toDate() : null,
            unreadCount: (unreadMap[_uid] as num?)?.toInt() ?? 0,
            isBlocked: contact.isBlocked,
            initials: contact.initials,
          ),
        );
      }

      results.sort((a, b) {
        final aTime =
            a.lastMessageAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bTime =
            b.lastMessageAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bTime.compareTo(aTime);
      });

      return results;
    });
  }

  Stream<List<ChatMessage>> watchMessages(String otherUid) {
    // Firestore rules use the parent chat's participants to authorize message
    // reads. Ensure that parent exists before subscribing to its subcollection.
    return Stream<void>.fromFuture(ensureChat(otherUid)).asyncExpand((_) {
      final chatId = chatIdFor(otherUid);
      return _chatRef(chatId)
          .collection('messages')
          .orderBy('createdAt')
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map(ChatMessage.fromDocument)
                .toList(growable: false),
          );
    });
  }

  Stream<CrescoContact?> watchContact(String otherUid) =>
      _contacts.watchContact(otherUid);

  Future<void> markChatRead(String otherUid) async {
    final chatId = chatIdFor(otherUid);
    await ensureChat(otherUid);

    final chat = _chatRef(chatId);
    final chatSnapshot = await chat.get();
    if (!chatSnapshot.exists) return;

    await chat.update({
      'unreadCount.$_uid': 0,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    final unreadMessages = await chat
        .collection('messages')
        .where('senderId', isEqualTo: otherUid)
        .limit(100)
        .get();

    if (unreadMessages.docs.isEmpty) return;

    final batch = _db.batch();
    for (final message in unreadMessages.docs) {
      final status = (message.data()['status'] ?? '').toString();
      if (status == 'sent' || status == 'delivered') {
        batch.update(message.reference, {'status': 'read'});
      }
    }
    await batch.commit();
  }

  Future<void> sendMessage({
    required CrescoContact contact,
    required String text,
  }) async {
    final cleanText = text.trim();
    if (cleanText.isEmpty) return;

    if (contact.uid.isEmpty || contact.uid == _uid) {
      throw StateError('Invalid contact for this conversation.');
    }

    if (contact.isBlocked) {
      throw StateError(
        'This contact is blocked. Unblock the contact to message them.',
      );
    }

    // The parent must exist first because the message-create security rule
    // checks the existing chat document's participants.
    await ensureChat(contact.uid);

    final chatId = chatIdFor(contact.uid);
    final chat = _chatRef(chatId);
    final message = chat.collection('messages').doc();
    final now = FieldValue.serverTimestamp();
    final participants = <String>[_uid, contact.uid]..sort();

    await _db.runTransaction((transaction) async {
      final existing = await transaction.get(chat);
      final existingData = existing.data() ?? <String, dynamic>{};
      final unread = Map<String, dynamic>.from(
        existingData['unreadCount'] ?? <String, dynamic>{},
      );
      final receiverUnread =
          ((unread[contact.uid] as num?)?.toInt() ?? 0) + 1;

      transaction.set(
        chat,
        {
          'participants': participants,
          'lastMessage': cleanText,
          'lastMessageAt': now,
          'lastMessageSenderId': _uid,
          'unreadCount': {
            _uid: 0,
            contact.uid: receiverUnread,
          },
          'updatedAt': now,
        },
        SetOptions(merge: true),
      );

      transaction.set(message, {
        'senderId': _uid,
        'recipientId': contact.uid,
        'text': cleanText,
        'createdAt': now,
        'status': 'sent',
      });
    });
  }

  Future<void> blockContact(CrescoContact contact) async {
    await _contacts.setBlocked(contactUid: contact.uid, blocked: true);
  }

  Future<void> unblockContact(CrescoContact contact) async {
    await _contacts.setBlocked(contactUid: contact.uid, blocked: false);
  }
}
