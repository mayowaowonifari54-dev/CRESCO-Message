import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../themes/app_colors.dart';
import '../../../contacts/models/contact_model.dart';
import '../../data/chat_service.dart';
import '../../models/chat_models.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.contactUid});
  final String contactUid;
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ChatService _service = ChatService.instance;
  final TextEditingController _composer = TextEditingController();
  final ScrollController _scroll = ScrollController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _service.markChatRead(widget.contactUid);
  }

  @override
  void dispose() { _composer.dispose(); _scroll.dispose(); super.dispose(); }

  Future<void> _send(CrescoContact contact) async {
    if (_sending || contact.isBlocked) return;
    final text = _composer.text.trim();
    if (text.isEmpty) return;
    setState(() => _sending = true);
    try {
      await _service.sendMessage(contact: contact, text: text);
      _composer.clear();
      await Future<void>.delayed(const Duration(milliseconds: 80));
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error is StateError ? error.message : 'Message could not be sent.')));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<CrescoContact?>(
      stream: _service.watchContact(widget.contactUid),
      builder: (context, contactSnapshot) {
        final contact = contactSnapshot.data;
        if (contactSnapshot.hasError) return const Scaffold(body: Center(child: Text('Could not load this contact.')));
        if (!contactSnapshot.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        if (contact == null) return const Scaffold(body: Center(child: Text('This contact is no longer available.')));

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back_rounded)),
            titleSpacing: 0,
            title: Row(children: [
              CircleAvatar(radius: 19, backgroundColor: CrescoColors.primary.withValues(alpha: 0.10), child: Text(contact.initials, style: const TextStyle(color: CrescoColors.primary, fontWeight: FontWeight.w800))),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(contact.displayName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)), Text(contact.isBlocked ? 'Blocked' : contact.crescoId, style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55)))])),
            ]),
            actions: [
              PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'block') await _service.blockContact(contact);
                  if (value == 'unblock') await _service.unblockContact(contact);
                  if (value == 'safety' && context.mounted) context.push('/safety/contact/${contact.uid}');
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: contact.isBlocked ? 'unblock' : 'block', child: Text(contact.isBlocked ? 'Unblock contact' : 'Block contact')),
                  const PopupMenuItem(value: 'safety', child: Text('Safety details')),
                ],
              ),
            ],
          ),
          body: Column(children: [
            if (contact.isBlocked)
              Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), color: Colors.red.withValues(alpha: 0.08), child: Row(children: [const Icon(Icons.block, color: Colors.red, size: 18), const SizedBox(width: 8), const Expanded(child: Text('This contact is blocked. You cannot send messages.')), TextButton(onPressed: () => _service.unblockContact(contact), child: const Text('Unblock'))])),
            Expanded(child: StreamBuilder<List<ChatMessage>>(
              stream: _service.watchMessages(contact.uid),
              builder: (context, snapshot) {
                if (snapshot.hasError) return const Center(child: Text('Could not load messages.'));
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final messages = snapshot.data!;
                if (messages.isEmpty) return const Center(child: Text('No messages yet. Start the conversation.'));
                WidgetsBinding.instance.addPostFrameCallback((_) { if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent); });
                return ListView.builder(controller: _scroll, padding: const EdgeInsets.fromLTRB(14, 18, 14, 14), itemCount: messages.length, itemBuilder: (context, index) => _MessageBubble(message: messages[index]));
              },
            )),
            SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(10, 8, 10, 10), child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(child: TextField(controller: _composer, minLines: 1, maxLines: 5, enabled: !contact.isBlocked && !_sending, textInputAction: TextInputAction.newline, decoration: InputDecoration(hintText: contact.isBlocked ? 'Unblock to message' : 'Message ${contact.displayName}', filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 12)))),
              const SizedBox(width: 8),
              IconButton.filled(onPressed: contact.isBlocked || _sending ? null : () => _send(contact), icon: _sending ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send_rounded)),
            ]))),
          ]),
        );
      },
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});
  final ChatMessage message;
  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final mine = message.isMine(uid);
    return Align(alignment: mine ? Alignment.centerRight : Alignment.centerLeft, child: Container(margin: const EdgeInsets.only(bottom: 7), constraints: const BoxConstraints(maxWidth: 320), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), decoration: BoxDecoration(color: mine ? CrescoColors.primary : Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.only(topLeft: const Radius.circular(18), topRight: const Radius.circular(18), bottomLeft: Radius.circular(mine ? 18 : 4), bottomRight: Radius.circular(mine ? 4 : 18))), child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Align(alignment: Alignment.centerLeft, child: Text(message.text, style: TextStyle(color: mine ? Colors.white : Theme.of(context).colorScheme.onSurface, fontSize: 15, height: 1.3))), const SizedBox(height: 4), Row(mainAxisSize: MainAxisSize.min, children: [Text(_time(message.createdAt), style: TextStyle(color: mine ? Colors.white.withValues(alpha: 0.68) : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.45), fontSize: 10)), if (mine) ...[const SizedBox(width: 4), Icon(_statusIcon(message.status), size: 13, color: Colors.white.withValues(alpha: 0.72))]])])));
  }
  IconData _statusIcon(MessageStatus status) => switch (status) { MessageStatus.sending => Icons.schedule, MessageStatus.sent => Icons.check, MessageStatus.delivered => Icons.done_all, MessageStatus.read => Icons.done_all, MessageStatus.failed => Icons.error_outline };
  String _time(DateTime d) { final h = d.hour % 12 == 0 ? 12 : d.hour % 12; return '$h:${d.minute.toString().padLeft(2, '0')} ${d.hour >= 12 ? 'PM' : 'AM'}'; }
}

