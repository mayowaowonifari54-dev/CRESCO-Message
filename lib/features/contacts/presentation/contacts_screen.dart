import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';

import '../../../../core/widgets/cresco_brand.dart';

import '../../../../themes/app_colors.dart';

import '../data/contact_service.dart';

import '../models/contact_model.dart';

class ContactsScreen extends StatefulWidget {

  const ContactsScreen({super.key});

  @override

  State<ContactsScreen> createState() => _ContactsScreenState();

}

class _ContactsScreenState extends State<ContactsScreen> {

  final ContactService _service = ContactService.instance;

  final TextEditingController _searchController = TextEditingController();

  String _query = '';

  @override

  void initState() {

    super.initState();

    _service.ensureCurrentUserPublicProfile();

  }

  @override

  void dispose() {

    _searchController.dispose();

    super.dispose();

  }

  Future<void> _addContact() async {

    final controller = TextEditingController();

    await showDialog<void>(

      context: context,

      builder: (dialogContext) => AlertDialog(

        title: const Text('Add by CRESCO ID'),

        content: TextField(

          controller: controller,

          autofocus: true,

          textCapitalization: TextCapitalization.characters,

          decoration: InputDecoration(

            labelText: 'CRESCO ID',

            hintText: 'CR-XXXXXXXX',

            prefixIcon: const Icon(Icons.badge_outlined),

            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),

          ),

        ),

        actions: [

          TextButton(

            onPressed: () => Navigator.of(dialogContext).pop(),

            child: const Text('Cancel'),

          ),

          FilledButton(

            onPressed: () async {

              final value = controller.text.trim();

              if (value.isEmpty) return;

              try {

                await _service.addContactByCrescoId(value);

                if (!dialogContext.mounted) return;

                Navigator.of(dialogContext).pop();

                _message('Contact added.');

              } catch (error) {

                if (!dialogContext.mounted) return;

                _message(error is StateError ? error.message : 'Could not add this contact.');

              }

            },

            child: const Text('Add'),

          ),

        ],

      ),

    );

    controller.dispose();

  }

  void _message(String text) {

    ScaffoldMessenger.of(context)

      ..hideCurrentSnackBar()

      ..showSnackBar(SnackBar(content: Text(text), behavior: SnackBarBehavior.floating));

  }

  void _showContact(CrescoContact contact) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) {
        final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.8;

        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Avatar(contact: contact, large: true),
                  const SizedBox(height: 12),
                  Text(
                    contact.displayName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(contact.crescoId, textAlign: TextAlign.center),
                  if (contact.isBlocked) ...[
                    const SizedBox(height: 10),
                    const Text(
                      'Blocked',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                  const SizedBox(height: 18),
                  ListTile(
                    leading: const Icon(Icons.chat_bubble_outline_rounded),
                    title: const Text('Message'),
                    enabled: !contact.isBlocked,
                    onTap: contact.isBlocked
                        ? null
                        : () {
                            Navigator.of(sheetContext).pop();
                            context.push('/chats/${contact.uid}');
                          },
                  ),
                  ListTile(
                    leading: Icon(
                      contact.isBlocked
                          ? Icons.lock_open_outlined
                          : Icons.block_outlined,
                    ),
                    title: Text(
                      contact.isBlocked
                          ? 'Unblock contact'
                          : 'Block contact',
                    ),
                    onTap: () async {
                      Navigator.of(sheetContext).pop();
                      try {
                        await _service.setBlocked(
                          contactUid: contact.uid,
                          blocked: !contact.isBlocked,
                        );
                      } catch (error) {
                        if (!mounted) return;
                        _message('Could not update this contact.');
                      }
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.person_outline_rounded),
                    title: const Text('View safety details'),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      context.push('/safety/contact/${contact.uid}');
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override

  Widget build(BuildContext context) {

    final colors = Theme.of(context).colorScheme;

    return Scaffold(

      backgroundColor: const Color(0xFFF6F8FC),

      body: SafeArea(

        bottom: false,

        child: Column(

          children: [

            Container(

              width: double.infinity,

              padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),

              decoration: BoxDecoration(

                gradient: CrescoColors.brandGradient,

                boxShadow: [BoxShadow(color: CrescoColors.primary.withValues(alpha: 0.16), blurRadius: 18, offset: const Offset(0, 8))],

              ),

              child: Column(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  Row(children: [

                    const CrescoBrand(compact: true, showMotto: false),

                    const Spacer(),

                    IconButton(

                      onPressed: () => context.go('/profile'),

                      icon: const Icon(Icons.person_outline_rounded, color: Colors.white),

                    ),

                  ]),

                  const SizedBox(height: 12),

                  const Text('Contacts', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),

                  const SizedBox(height: 4),

                  Text('People you trust and connect with.', style: TextStyle(color: Colors.white.withValues(alpha: 0.78))),

                ],

              ),

            ),

            Expanded(

              child: StreamBuilder<List<CrescoContact>>(

                stream: _service.watchContacts(),

                builder: (context, snapshot) {

                  if (snapshot.hasError) return _ErrorState(message: 'Could not load contacts.');

                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                  final contacts = snapshot.data!.where((contact) {

                    final q = _query.toLowerCase();

                    return q.isEmpty || contact.displayName.toLowerCase().contains(q) || contact.crescoId.toLowerCase().contains(q);

                  }).toList();

                  return ListView(

                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 110),

                    children: [

                      TextField(

                        controller: _searchController,

                        onChanged: (value) => setState(() => _query = value),

                        decoration: InputDecoration(

                          hintText: 'Search contacts or CRESCO ID',

                          prefixIcon: const Icon(Icons.search_rounded),

                          filled: true,

                          fillColor: colors.surface,

                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(17), borderSide: BorderSide.none),

                        ),

                      ),

                      const SizedBox(height: 18),

                      Row(children: [

                        const Text('Your Contacts', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),

                        const Spacer(),

                        Text('${contacts.length}', style: TextStyle(color: colors.onSurface.withValues(alpha: 0.55))),

                      ]),

                      const SizedBox(height: 10),

                      if (contacts.isEmpty)

                        const Padding(

                          padding: EdgeInsets.only(top: 70),

                          child: Center(child: Text('No contacts yet. Add someone using their CRESCO ID.')),

                        )

                      else

                        ...contacts.map((contact) => Padding(

                              padding: const EdgeInsets.only(bottom: 9),

                              child: Card(

                                elevation: 0,

                                child: ListTile(

                                  onTap: () => _showContact(contact),

                                  leading: _Avatar(contact: contact),

                                  title: Row(children: [

                                    Expanded(child: Text(contact.displayName, style: const TextStyle(fontWeight: FontWeight.w700))),

                                    if (contact.isBlocked) const _BlockedBadge(),

                                  ]),

                                  subtitle: Text('${contact.relationship} • ${contact.crescoId}'),

                                  trailing: const Icon(Icons.chevron_right_rounded),

                                ),

                              ),

                            )),

                    ],

                  );

                },

              ),

            ),

          ],

        ),

      ),

      floatingActionButton: FloatingActionButton(onPressed: _addContact, child: const Icon(Icons.person_add_alt_1_rounded)),

      bottomNavigationBar: NavigationBar(

        selectedIndex: 1,

        onDestinationSelected: (index) {

          switch (index) {

            case 0: context.go('/home'); break;

            case 1: break;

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

}

class _Avatar extends StatelessWidget {

  const _Avatar({required this.contact, this.large = false});

  final CrescoContact contact;

  final bool large;

  @override

  Widget build(BuildContext context) {

    final size = large ? 72.0 : 50.0;

    return Container(

      width: size,

      height: size,

      decoration: BoxDecoration(shape: BoxShape.circle, gradient: contact.isOfficial ? CrescoColors.brandGradient : LinearGradient(colors: [CrescoColors.primary.withValues(alpha: 0.18), CrescoColors.primary.withValues(alpha: 0.07)])),

      alignment: Alignment.center,

      child: Text(contact.initials, style: TextStyle(color: contact.isOfficial ? Colors.white : CrescoColors.primary, fontSize: large ? 25 : 17, fontWeight: FontWeight.w800)),

    );

  }

}

class _BlockedBadge extends StatelessWidget {

  const _BlockedBadge();

  @override

  Widget build(BuildContext context) => Container(

        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),

        decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.09), borderRadius: BorderRadius.circular(20)),

        child: const Text('Blocked', style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.w700)),

      );

}

class _ErrorState extends StatelessWidget {

  const _ErrorState({required this.message});

  final String message;

  @override

  Widget build(BuildContext context) => Center(child: Text(message));

}
