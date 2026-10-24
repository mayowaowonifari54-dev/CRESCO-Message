
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../themes/app_colors.dart';
import '../../../../core/services/zego_call_service.dart';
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
  bool _reviewing = false;
  bool _calling = false;
  String? _callType;
  String _wallpaper = 'blue';

  static const Map<String, List<Color>> _wallpapers = {
    'blue': [Color(0xFFB9DEFF), Color(0xFF4C9DE8)],
    'sunset': [Color(0xFFFFD1A8), Color(0xFFCB6C82)],
    'forest': [Color(0xFFBDE4CF), Color(0xFF347D69)],
    'night': [Color(0xFF263552), Color(0xFF080D1C)],
    'plain': [Color(0xFFF4F6FA), Color(0xFFDCE2EB)],
  };

  @override
  void initState() {
    super.initState();
    _loadWallpaper();

    _service.markChatRead(widget.contactUid).catchError((Object error) {
      debugPrint('CRESCO markChatRead error: $error');
    });
  }

  Future<void> _loadWallpaper() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('cresco_chat_wallpaper') ?? 'blue';

      if (!mounted) return;

      setState(() {
        _wallpaper = _wallpapers.containsKey(saved) ? saved : 'blue';
      });
    } catch (error) {
      debugPrint('CRESCO wallpaper loading error: $error');
    }
  }

  @override
  void dispose() {
    _composer.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _startCall(
    CrescoContact contact, {
    required bool video,
    required bool restricted,
  }) async {
    if (_calling || contact.isBlocked || restricted) return;

    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Voice and video calls are not enabled on the web version yet.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _calling = true;
      _callType = video ? 'video' : 'voice';
    });

    try {
      final calls = ZegoCallService.instance;

      final sent = video
          ? await calls.startVideoCall(
              contactUid: contact.uid,
              contactName: contact.displayName,
            )
          : await calls.startVoiceCall(
              contactUid: contact.uid,
              contactName: contact.displayName,
            );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            sent
                ? '${video ? 'Video' : 'Voice'} call invitation sent.'
                : 'The call invitation could not be sent. Check the recipient and ZEGO configuration.',
          ),
        ),
      );
    } on UnsupportedError catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message.toString())),
      );
    } on StateError catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message.toString())),
      );
    } catch (error, stackTrace) {
      debugPrint('CRESCO call start error: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not start the ${video ? 'video' : 'voice'} call. '
            'Check your connection and calling setup.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _calling = false;
          _callType = null;
        });
      }
    }
  }

  Future<void> _send(CrescoContact contact) async {
    if (_sending || contact.isBlocked) return;

    final text = _composer.text.trim();
    if (text.isEmpty) return;

    setState(() => _sending = true);

    try {
      await _service.sendMessage(contact: contact, text: text);

      if (!mounted) return;

      _composer.clear();

      await Future<void>.delayed(const Duration(milliseconds: 80));

      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    } catch (error) {
      if (!mounted) return;

      final message = error is StateError
          ? error.message.toString()
          : 'Message could not be sent.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  Future<void> _reviewSafety(CrescoContact contact) async {
    if (_reviewing || contact.isBlocked) return;

    setState(() => _reviewing = true);

    try {
      await _service.reviewSuspiciousContact(contact.uid);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Safety warning reviewed. The contact remains marked suspicious.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      final message = error is StateError
          ? error.message.toString()
          : 'Could not review the safety warning.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) {
        setState(() => _reviewing = false);
      }
    }
  }

  Widget _buildSafetyNotice(CrescoContact contact) {
    if (contact.isBlocked) {
      return const SizedBox.shrink();
    }

    if (contact.trustLevel == 'suspicious' &&
        (contact.isRestricted || !contact.safetyReviewed)) {
      return _SafetyNotice(
        icon: Icons.gpp_bad_outlined,
        title: 'Messaging restricted',
        message:
            'This contact is marked suspicious. Review the warning before '
            'messaging. Reviewing it will not mark the contact as trusted.',
        color: Colors.red,
        child: OutlinedButton(
          onPressed: _reviewing ? null : () => _reviewSafety(contact),
          child: _reviewing
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Review safety warning'),
        ),
      );
    }

    if (contact.trustLevel == 'suspicious' && contact.safetyReviewed) {
      return const _SafetyNotice(
        icon: Icons.warning_amber_rounded,
        title: 'Stay cautious',
        message:
            'You reviewed this contact’s warning, but the contact remains '
            'marked suspicious. Avoid sharing sensitive information.',
        color: Colors.orange,
      );
    }

    if (contact.trustLevel == 'unknown') {
      return const _SafetyNotice(
        icon: Icons.person_search_outlined,
        title: 'Unknown contact',
        message:
            'You can message this contact, but verify their identity before '
            'sharing sensitive information.',
        color: Colors.orange,
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildMessages(String contactUid) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _wallpapers[_wallpaper] ?? _wallpapers['blue']!,
        ),
      ),
      child: StreamBuilder<List<ChatMessage>>(
        stream: _service.watchMessages(contactUid),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            debugPrint('CRESCO watchMessages error: ${snapshot.error}');

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      size: 42,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Could not load messages',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Check your connection and Firestore permissions.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    SelectableText(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final messages = snapshot.data ?? <ChatMessage>[];

          if (messages.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No messages yet. Start the conversation.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            );
          }

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_scroll.hasClients) {
              final max = _scroll.position.maxScrollExtent;
              if (_scroll.position.pixels < max) {
                _scroll.jumpTo(max);
              }
            }
          });

          return ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
            itemCount: messages.length,
            itemBuilder: (context, index) {
              return _MessageBubble(message: messages[index]);
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<CrescoContact?>(
      stream: _service.watchContact(widget.contactUid),
      builder: (context, contactSnapshot) {
        final contact = contactSnapshot.data;

        if (contactSnapshot.hasError) {
          debugPrint('CRESCO watchContact error: ${contactSnapshot.error}');

          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                onPressed: () {
                  if (context.canPop()) context.pop();
                },
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
            body: const Center(
              child: Text('Could not load this contact.'),
            ),
          );
        }

        if (!contactSnapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (contact == null) {
          return const Scaffold(
            body: Center(
              child: Text('This contact is no longer available.'),
            ),
          );
        }

        final restricted = !contact.isBlocked &&
            (contact.isRestricted ||
                (contact.trustLevel == 'suspicious' &&
                    !contact.safetyReviewed));

        final callingDisabled =
            _calling || contact.isBlocked || restricted || kIsWeb;

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: () {
                if (context.canPop()) context.pop();
              },
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            titleSpacing: 0,
            title: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                context.push('/contacts/info/${contact.uid}');
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    _ContactHeaderAvatar(
                      contactUid: contact.uid,
                      initials: contact.initials,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            contact.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            contact.isBlocked
                                ? 'Blocked'
                                : restricted
                                    ? 'Messaging restricted'
                                    : contact.trustLevel == 'suspicious'
                                        ? 'Use caution'
                                        : contact.crescoId,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.55),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              IconButton(
                tooltip: kIsWeb
                    ? 'Calls are not available on web yet'
                    : 'Voice call',
                onPressed: callingDisabled
                    ? null
                    : () => _startCall(
                          contact,
                          video: false,
                          restricted: restricted,
                        ),
                icon: _calling && _callType == 'voice'
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.call_rounded),
              ),
              IconButton(
                tooltip: kIsWeb
                    ? 'Calls are not available on web yet'
                    : 'Video call',
                onPressed: callingDisabled
                    ? null
                    : () => _startCall(
                          contact,
                          video: true,
                          restricted: restricted,
                        ),
                icon: _calling && _callType == 'video'
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.videocam_rounded),
              ),
              PopupMenuButton<String>(
                onSelected: (value) async {
                  try {
                    if (value == 'block') {
                      await _service.blockContact(contact);
                    } else if (value == 'unblock') {
                      await _service.unblockContact(contact);
                    } else if (value == 'safety' && context.mounted) {
                      context.push('/safety/contact/${contact.uid}');
                    }
                  } catch (error) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Action failed: $error')),
                    );
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: contact.isBlocked ? 'unblock' : 'block',
                    child: Text(
                      contact.isBlocked
                          ? 'Unblock contact'
                          : 'Block contact',
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'safety',
                    child: Text('Safety details'),
                  ),
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              if (contact.isBlocked)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  color: Colors.red.withValues(alpha: 0.08),
                  child: Row(
                    children: [
                      const Icon(Icons.block, color: Colors.red, size: 18),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'This contact is blocked. You cannot send messages.',
                        ),
                      ),
                      TextButton(
                        onPressed: () => _service.unblockContact(contact),
                        child: const Text('Unblock'),
                      ),
                    ],
                  ),
                ),
              _buildSafetyNotice(contact),
              Expanded(child: _buildMessages(contact.uid)),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _composer,
                          minLines: 1,
                          maxLines: 5,
                          enabled: !contact.isBlocked &&
                              !restricted &&
                              !_sending,
                          textInputAction: TextInputAction.newline,
                          decoration: InputDecoration(
                            hintText: contact.isBlocked
                                ? 'Unblock to message'
                                : restricted
                                    ? 'Review safety warning to message'
                                    : 'Message ${contact.displayName}',
                            filled: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 17,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: contact.isBlocked || restricted || _sending
                            ? null
                            : () => _send(contact),
                        icon: _sending
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ContactHeaderAvatar extends StatelessWidget {
  const _ContactHeaderAvatar({
    required this.contactUid,
    required this.initials,
  });

  final String contactUid;
  final String initials;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('cresco_public_profiles')
          .doc(contactUid)
          .snapshots(),
      builder: (context, snapshot) {
        final profile = snapshot.data?.data();
        final photoUrl = profile?['photoUrl'];
        final hasPhoto = photoUrl is String && photoUrl.trim().isNotEmpty;

        return CircleAvatar(
          radius: 19,
          backgroundColor: CrescoColors.primary.withValues(alpha: 0.10),
          foregroundImage:
              hasPhoto ? NetworkImage(photoUrl.trim()) : null,
          onForegroundImageError: hasPhoto
              ? (exception, stackTrace) {
                  debugPrint(
                    'CRESCO chat avatar image error: $exception',
                  );
                }
              : null,
          child: Text(
            initials,
            style: const TextStyle(
              color: CrescoColors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        );
      },
    );
  }
}

class _SafetyNotice extends StatelessWidget {
  const _SafetyNotice({
    required this.icon,
    required this.title,
    required this.message,
    required this.color,
    this.child,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color color;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        border: Border.all(color: color.withValues(alpha: 0.40)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(message),
          if (child != null) ...[
            const SizedBox(height: 8),
            child!,
          ],
        ],
      ),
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

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 7),
        constraints: const BoxConstraints(maxWidth: 320),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: mine
              ? CrescoColors.primary
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(mine ? 18 : 4),
            bottomRight: Radius.circular(mine ? 4 : 18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                message.text,
                style: TextStyle(
                  color: mine
                      ? Colors.white
                      : Theme.of(context).colorScheme.onSurface,
                  fontSize: 15,
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _time(message.createdAt),
                  style: TextStyle(
                    color: mine
                        ? Colors.white.withValues(alpha: 0.68)
                        : Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.45),
                    fontSize: 10,
                  ),
                ),
                if (mine) ...[
                  const SizedBox(width: 4),
                  Icon(
                    _statusIcon(message.status),
                    size: 13,
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _statusIcon(MessageStatus status) => switch (status) {
        MessageStatus.sending => Icons.schedule,
        MessageStatus.sent => Icons.check,
        MessageStatus.delivered => Icons.done_all,
        MessageStatus.read => Icons.done_all,
        MessageStatus.failed => Icons.error_outline,
      };

  String _time(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    return '$h:${d.minute.toString().padLeft(2, '0')} '
        '${d.hour >= 12 ? 'PM' : 'AM'}';
  }
}
