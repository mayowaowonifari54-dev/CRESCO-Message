import 'package:flutter/material.dart';
import '../../data/safety_store.dart';

class BlockedAccountsScreen extends StatelessWidget {
  const BlockedAccountsScreen({super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: SafetyStore.instance,
        builder: (context, _) {
          final contacts = SafetyStore.instance.blockedContacts;
          return Scaffold(
            appBar: AppBar(title: const Text('Blocked accounts')),
            body: contacts.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.block_rounded, size: 52),
                          SizedBox(height: 14),
                          Text('No blocked accounts',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              )),
                          SizedBox(height: 6),
                          Text('Accounts you block will appear here.',
                              textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: contacts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final contact = contacts[index];
                      return ListTile(
                        tileColor: Theme.of(context).colorScheme.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        leading: CircleAvatar(child: Text(contact.initials)),
                        title: Text(contact.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                            )),
                        subtitle: const Text('Blocked from contacting you'),
                        trailing: TextButton(
                          onPressed: () =>
                              SafetyStore.instance.unblockContact(contact.id),
                          child: const Text('Unblock'),
                        ),
                      );
                    },
                  ),
          );
        },
      );
}
