import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/cresco_brand.dart';
import '../../../../themes/app_colors.dart';
import '../../data/chat_service.dart';
import '../../models/chat_models.dart';

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});
  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  final ChatService _service = ChatService.instance;
  final TextEditingController _search = TextEditingController();
  String _filter = 'All';
  String _query = '';

  @override
  void dispose() { _search.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          _header(context),
          Expanded(child: StreamBuilder<List<ChatSummary>>(
            stream: _service.watchChats(),
            builder: (context, snapshot) {
              if (snapshot.hasError) return const Center(child: Text('Could not load chats.'));
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              final chats = snapshot.data!.where((chat) {
                final q = _query.trim().toLowerCase();
                final matches = q.isEmpty || chat.contactName.toLowerCase().contains(q) || chat.contactCrescoId.toLowerCase().contains(q) || chat.lastMessage.toLowerCase().contains(q);
                if (_filter == 'Blocked') return matches && chat.isBlocked;
                return matches;
              }).toList();
              return ListView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 100),
                children: [
                  TextField(
                    controller: _search,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Search chats, people, or CRESCO ID',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: colors.surface,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 38,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: ['All', 'Personal', 'Blocked'].map((filter) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(label: Text(filter), selected: _filter == filter, onSelected: (_) => setState(() => _filter = filter)),
                      )).toList(),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (chats.isEmpty)
                    const Padding(padding: EdgeInsets.only(top: 90), child: Center(child: Text('No conversations yet. Add a contact to start chatting.')))
                  else
                    ...chats.map((chat) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        elevation: 0,
                        child: ListTile(
                          onTap: () => context.push('/chats/${chat.contactUid}'),
                          leading: _Avatar(initials: chat.initials, blocked: chat.isBlocked),
                          title: Row(children: [
                            Expanded(child: Text(chat.contactName, style: const TextStyle(fontWeight: FontWeight.w700))),
                            if (chat.isBlocked) const _BlockedLabel(),
                          ]),
                          subtitle: Text(chat.isBlocked ? 'Contact blocked' : (chat.lastMessage.isEmpty ? 'Start a conversation' : chat.lastMessage), maxLines: 1, overflow: TextOverflow.ellipsis),
                          trailing: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            if (chat.lastMessageAt != null) Text(_time(chat.lastMessageAt!)),
                            if (chat.unreadCount > 0) ...[
                              const SizedBox(height: 5),
                              CircleAvatar(radius: 10, child: Text('${chat.unreadCount}', style: const TextStyle(fontSize: 10))),
                            ],
                          ]),
                        ),
                      ),
                    )),
                ],
              );
            },
          )),
        ]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          switch (index) {
            case 0: break;
            case 1: context.go('/contacts'); break;
            case 2: context.go('/discover'); break;
            case 3: context.go('/safety'); break;
            case 4: context.go('/profile'); break;
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline_rounded), selectedIcon: Icon(Icons.chat_bubble_rounded), label: 'Chats'),
          NavigationDestination(icon: Icon(Icons.people_outline_rounded), selectedIcon: Icon(Icons.people_rounded), label: 'Contacts'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore_rounded), label: 'Discover'),
          NavigationDestination(icon: Icon(Icons.shield_outlined), selectedIcon: Icon(Icons.shield_rounded), label: 'Safety'),
          NavigationDestination(icon: Icon(Icons.more_horiz_rounded), label: 'More'),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
    decoration: BoxDecoration(gradient: CrescoColors.brandGradient, boxShadow: [BoxShadow(color: CrescoColors.primary.withValues(alpha: 0.16), blurRadius: 18, offset: const Offset(0, 8))]),
    child: Row(children: [
      const CrescoBrand(compact: true, showMotto: false),
      const Spacer(),
      IconButton(onPressed: () => context.go('/profile'), icon: const Icon(Icons.person_outline_rounded, color: Colors.white)),
    ]),
  );

  String _time(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${date.hour >= 12 ? 'PM' : 'AM'}';
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials, required this.blocked});
  final String initials;
  final bool blocked;
  @override
  Widget build(BuildContext context) => Stack(children: [
    CircleAvatar(radius: 25, backgroundColor: CrescoColors.primary.withValues(alpha: 0.10), child: Text(initials, style: const TextStyle(color: CrescoColors.primary, fontWeight: FontWeight.w800))),
    if (blocked) Positioned(right: 0, bottom: 0, child: Container(width: 18, height: 18, decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)), child: const Icon(Icons.block, color: Colors.white, size: 11))),
  ]);
}

class _BlockedLabel extends StatelessWidget {
  const _BlockedLabel();
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)), child: const Text('Blocked', style: TextStyle(color: Colors.red, fontSize: 9, fontWeight: FontWeight.w700)));
}
