import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.createdAt,
    required this.status,
  });

  final String id;
  final String senderId;
  final String text;
  final DateTime createdAt;
  final MessageStatus status;

  bool isMine(String uid) => senderId == uid;

  factory ChatMessage.fromDocument(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final timestamp = data['createdAt'];
    return ChatMessage(
      id: doc.id,
      senderId: (data['senderId'] ?? '').toString(),
      text: (data['text'] ?? '').toString(),
      createdAt: timestamp is Timestamp ? timestamp.toDate() : DateTime.now(),
      status: MessageStatus.values.firstWhere(
        (value) => value.name == data['status'],
        orElse: () => MessageStatus.sent,
      ),
    );
  }
}

enum MessageStatus { sending, sent, delivered, read, failed }

class ChatSummary {
  const ChatSummary({
    required this.chatId,
    required this.contactUid,
    required this.contactName,
    required this.contactCrescoId,
    required this.lastMessage,
    required this.lastMessageAt,
    required this.unreadCount,
    required this.isBlocked,
    required this.initials,
  });

  final String chatId;
  final String contactUid;
  final String contactName;
  final String contactCrescoId;
  final String lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final bool isBlocked;
  final String initials;
}
