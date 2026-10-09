import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/safety_store.dart';
import '../../models/safety_models.dart';
import '../../services/safety_engine.dart';
import '../widgets/trust_indicator.dart';

class SafetyContactScreen extends StatelessWidget {
  const SafetyContactScreen({super.key, required this.contactId});
  final String contactId;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: SafetyStore.instance,
        builder: (context, _) {
          final contact = SafetyStore.instance.findContact(contactId);
          if (contact == null) {
            return Scaffold(
              appBar: AppBar(title: const Text('Safety')),
              body: const Center(child: Text('Account not found.')),
            );
          }

          final assessment = const SafetyEngine().assess(
            trustLevel: contact.trustLevel,
            isBlocked: contact.blocked,
            isRestricted: contact.restricted,
          );

          return Scaffold(
            appBar: AppBar(title: const Text('Contact safety')),
            body: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      child: Text(contact.initials,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          )),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(contact.name,
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                              )),
                          if (contact.relationship != null)
                            Text(contact.relationship!),
                        ],
                      ),
                    ),
                    TrustIndicator(level: contact.trustLevel),
                  ],
                ),
                const SizedBox(height: 22),
                _AssessmentCard(assessment: assessment),
                const SizedBox(height: 18),
                _ActionTile(
                  icon: contact.blocked
                      ? Icons.check_circle_outline
                      : Icons.block_rounded,
                  title: contact.blocked ? 'Unblock account' : 'Block account',
                  subtitle: contact.blocked
                      ? 'Allow this account to contact you again.'
                      : 'Stop this account from contacting you.',
                  danger: !contact.blocked,
                  onTap: () {
                    if (contact.blocked) {
                      SafetyStore.instance.unblockContact(contact.id);
                    } else {
                      SafetyStore.instance.blockContact(contact.id);
                    }
                  },
                ),
                const SizedBox(height: 10),
                _ActionTile(
                  icon: contact.restricted
                      ? Icons.lock_open_rounded
                      : Icons.lock_outline_rounded,
                  title: contact.restricted
                      ? 'Remove restriction'
                      : 'Restrict account',
                  subtitle: contact.restricted
                      ? 'Return this account to normal interaction.'
                      : 'Reduce interaction without fully blocking the account.',
                  onTap: () {
                    if (contact.restricted) {
                      SafetyStore.instance.allowContact(contact.id);
                    } else {
                      SafetyStore.instance.restrictContact(contact.id);
                    }
                  },
                ),
                const SizedBox(height: 10),
                _ActionTile(
                  icon: Icons.flag_outlined,
                  title: 'Report account',
                  subtitle: 'Send a safety report for review.',
                  onTap: () => context.push(
                    '/safety/report/${contact.id}',
                    extra: contact.name,
                  ),
                ),
              ],
            ),
          );
        },
      );
}

class _AssessmentCard extends StatelessWidget {
  const _AssessmentCard({required this.assessment});
  final SafetyAssessment assessment;

  @override
  Widget build(BuildContext context) {
    final color = switch (assessment.action) {
      SafetyAction.allow => Colors.green,
      SafetyAction.warn => Colors.orange,
      SafetyAction.restrict => Colors.redAccent,
    };

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: .16)),
      ),
      child: Row(
        children: [
          Icon(
            assessment.action == SafetyAction.allow
                ? Icons.verified_user_rounded
                : assessment.action == SafetyAction.warn
                    ? Icons.warning_amber_rounded
                    : Icons.shield_rounded,
            color: color,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              assessment.summary,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color =
        danger ? Colors.redAccent : Theme.of(context).colorScheme.primary;

    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Theme.of(context).dividerColor.withValues(alpha: .5),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: danger ? color : null,
                        )),
                    const SizedBox(height: 3),
                    Text(subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        )),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
