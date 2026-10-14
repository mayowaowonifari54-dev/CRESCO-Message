import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/cresco_brand.dart';
import '../../data/safety_store.dart';
import '../../models/safety_models.dart';
import '../widgets/safety_setting_tile.dart';
import '../widgets/safety_status_card.dart';
import '../widgets/trust_indicator.dart';

class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key});

  void _goBack(BuildContext context) {
    // Preserve the route the user came from whenever GoRouter has history.
    if (context.canPop()) {
      context.pop();
    } else {
      // Safety can also be opened directly (for example, from a deep link).
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: SafetyStore.instance,
        builder: (context, _) {
          final store = SafetyStore.instance;
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        Row(
                          children: [
                            IconButton(
                              tooltip: 'Back',
                              onPressed: () => _goBack(context),
                              icon: const Icon(Icons.arrow_back_rounded),
                            ),
                            const SizedBox(width: 4),
                            const Expanded(
                              child: CrescoBrand(
                                compact: true,
                                showMotto: false,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Safety information',
                              onPressed: () => _showSafetyInfo(context),
                              icon: const Icon(Icons.info_outline_rounded),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Safety Center',
                          style: TextStyle(
                            fontSize: 29,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          'Understand and control how CRESCO protects your account and connections.',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF2563EB), Color(0xFF6366F1)],
                            ),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Row(
                            children: [
                              CircleAvatar(
                                radius: 25,
                                backgroundColor: Colors.white24,
                                child: Icon(
                                  Icons.shield_rounded,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                              SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Safety is active',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'CRESCO uses proportional safety signals instead of assuming suspicion is proof.',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                        height: 1.35,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        SafetyStatusCard(
                          title: 'Trust Intelligence',
                          subtitle:
                              'Understand why a connection may be allowed, flagged for caution, or restricted.',
                          icon: Icons.verified_user_outlined,
                          onTap: () => _showTrustInfo(context),
                        ),
                        const SizedBox(height: 12),
                        SafetyStatusCard(
                          title: 'Blocked accounts',
                          subtitle:
                              '${store.blockedContacts.length} blocked account${store.blockedContacts.length == 1 ? '' : 's'}.',
                          icon: Icons.block_rounded,
                          accent: Colors.redAccent,
                          onTap: () => context.push('/safety/blocked'),
                        ),
                        const SizedBox(height: 12),
                        SafetyStatusCard(
                          title: 'Reports',
                          subtitle:
                              '${store.reports.length} report${store.reports.length == 1 ? '' : 's'} submitted on this device.',
                          icon: Icons.flag_outlined,
                          accent: Colors.orange,
                          onTap: () => _showReports(context),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Safety controls',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SafetySettingTile(
                          title: 'Unknown contact requests',
                          subtitle:
                              'Allow people you do not know to request contact.',
                          icon: Icons.person_add_alt_1_rounded,
                          value: store.allowUnknownContacts,
                          onChanged: store.setAllowUnknownContacts,
                        ),
                        const SizedBox(height: 10),
                        SafetySettingTile(
                          title: 'Group invitations',
                          subtitle:
                              'Allow invitations from unapproved contacts.',
                          icon: Icons.groups_rounded,
                          value: store.allowGroupInvites,
                          onChanged: store.setAllowGroupInvites,
                        ),
                        const SizedBox(height: 10),
                        SafetySettingTile(
                          title: 'Safety warnings',
                          subtitle:
                              'Show caution signals for unknown or suspicious accounts.',
                          icon: Icons.warning_amber_rounded,
                          value: store.showSafetyWarnings,
                          onChanged: store.setShowSafetyWarnings,
                        ),
                        const SizedBox(height: 10),
                        SafetySettingTile(
                          title: 'Guardian safety controls',
                          subtitle:
                              'Enable the protected-account safety control layer.',
                          icon: Icons.family_restroom_rounded,
                          value: store.guardianControlsEnabled,
                          onChanged: store.setGuardianControlsEnabled,
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Account safety',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SafetyStatusCard(
                          title: 'Safety contacts',
                          subtitle:
                              'Review trust and safety actions for connections.',
                          icon: Icons.people_outline_rounded,
                          onTap: () => _showContacts(context),
                        ),
                        const SizedBox(height: 12),
                        SafetyStatusCard(
                          title: 'Appeals',
                          subtitle:
                              'Challenge a safety restriction you believe is incorrect.',
                          icon: Icons.gavel_outlined,
                          accent: Colors.deepPurple,
                          onTap: () => context.push('/safety/appeal'),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: .07),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.lock_outline_rounded,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Privacy boundary: CRESCO does not treat private conversations as automatically readable by guardians or the platform. Safety actions should be explicit, proportional and reviewable.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    height: 1.45,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );

  void _showSafetyInfo(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => const SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(22, 8, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'How CRESCO Safety works',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 10),
              Text(
                'CRESCO combines account safety settings with relationship, trust and risk signals. Depending on the situation, an interaction may be allowed, accompanied by a warning, or restricted.',
                style: TextStyle(height: 1.5),
              ),
              SizedBox(height: 10),
              Text(
                'Reports and automated signals are indicators to review, not automatic proof of wrongdoing. Safety decisions should be proportional and open to review.',
                style: TextStyle(height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTrustInfo(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Trust Intelligence',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'A privacy-conscious way to understand a connection before deciding how to interact. A label is context, not a verdict.',
                style: TextStyle(color: Colors.grey.shade700, height: 1.5),
              ),
              const SizedBox(height: 16),
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  TrustIndicator(level: TrustLevel.trusted),
                  TrustIndicator(level: TrustLevel.known),
                  TrustIndicator(level: TrustLevel.unknown),
                  TrustIndicator(level: TrustLevel.suspicious),
                ],
              ),
              const SizedBox(height: 18),
              _TrustExplanationRow(
                icon: Icons.check_circle_outline_rounded,
                title: 'Allow',
                description:
                    'Let the interaction continue when no active safety control requires a warning or restriction.',
                color: Colors.green,
              ),
              const SizedBox(height: 12),
              _TrustExplanationRow(
                icon: Icons.warning_amber_rounded,
                title: 'Warn',
                description:
                    'Show a clear caution when relevant signals need the user’s attention. The user should be told why a warning appears when that information is available.',
                color: Colors.orange,
              ),
              const SizedBox(height: 12),
              _TrustExplanationRow(
                icon: Icons.shield_outlined,
                title: 'Restrict',
                description:
                    'Limit an interaction when a safety rule or user action requires it—for example, when an account has been blocked.',
                color: Colors.redAccent,
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest
                      .withValues(alpha: .55),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  'Fairness rule: a report by itself does not prove misconduct. CRESCO should avoid public accusations, explain relevant signals where possible, and provide a way to challenge restrictions.',
                  style: TextStyle(height: 1.45, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showContacts(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => AnimatedBuilder(
        animation: SafetyStore.instance,
        builder: (context, _) {
          final contacts = SafetyStore.instance.contacts;
          return SafeArea(
            child: SizedBox(
              height: MediaQuery.sizeOf(context).height * .72,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                itemCount: contacts.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Contact safety',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    );
                  }
                  final contact = contacts[index - 1];
                  return ListTile(
                    leading: CircleAvatar(child: Text(contact.initials)),
                    title: Text(
                      contact.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      contact.blocked
                          ? 'Blocked'
                          : contact.restricted
                              ? 'Restricted'
                              : contact.relationship ??
                                  'No verified relationship',
                    ),
                    trailing: TrustIndicator(
                      level: contact.trustLevel,
                      compact: true,
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      context.push('/safety/contact/${contact.id}');
                    },
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  void _showReports(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => AnimatedBuilder(
        animation: SafetyStore.instance,
        builder: (context, _) {
          final reports = SafetyStore.instance.reports;
          return SafeArea(
            child: SizedBox(
              height: MediaQuery.sizeOf(context).height * .65,
              child: reports.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(30),
                        child: Text(
                          'No reports have been submitted from this device.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: reports.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return const Text(
                            'Submitted reports',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          );
                        }
                        final report = reports[index - 1];
                        return ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.flag_outlined),
                          ),
                          title: Text(report.contactName),
                          subtitle: Text(
                            '${report.reason.name} • ${report.status}',
                          ),
                        );
                      },
                    ),
            ),
          );
        },
      ),
    );
  }
}

class _TrustExplanationRow extends StatelessWidget {
  const _TrustExplanationRow({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 23),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 3),
              Text(
                description,
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
