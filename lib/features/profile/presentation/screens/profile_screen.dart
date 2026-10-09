import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/cresco_brand.dart';
import '../../../../themes/app_colors.dart';
import '../../services/profile_settings_service.dart';
import '../../widgets/profile_avatar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  ProfileSettingsService get _service => ProfileSettingsService.instance;

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'C';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'.toUpperCase();
  }

  Future<void> _editDisplayName(BuildContext context, String currentName) async {
    final controller = TextEditingController(text: currentName);
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        bool saving = false;
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Edit display name'),
              content: Form(
                key: formKey,
                child: TextFormField(
                  controller: controller,
                  autofocus: true,
                  maxLength: 60,
                  decoration: const InputDecoration(
                    labelText: 'Display name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a display name.';
                    }
                    return null;
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setState(() => saving = true);
                          try {
                            await _service.updateDisplayName(controller.text);
                            if (dialogContext.mounted) Navigator.of(dialogContext).pop();
                          } catch (error) {
                            if (!dialogContext.mounted) return;
                            setState(() => saving = false);
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(content: Text(error.toString().replaceFirst('Invalid argument(s): ', ''))),
                            );
                          }
                        },
                  child: saving
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push('/profile/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _service.watchProfile(),
        builder: (context, snapshot) {
          final data = snapshot.data?.data() ?? <String, dynamic>{};
          final name = (data['displayName'] as String?)?.trim();
          final displayName = name == null || name.isEmpty ? 'CRESCO User' : name;
          final crescoId = (data['crescoId'] as String?) ?? 'Not available';
          final category = (data['ageCategory'] as String?) ?? 'Account';

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
            children: [
              const Center(child: CrescoBrand(showMotto: false)),
              const SizedBox(height: 22),
              Center(child: ProfileAvatar(initials: _initials(displayName), radius: 48)),
              const SizedBox(height: 14),
              Center(
                child: Text(
                  displayName,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(height: 5),
              Center(
                child: Text(
                  crescoId,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(child: _CategoryChip(label: category)),
              const SizedBox(height: 26),
              _ProfileCard(
                children: [
                  _ProfileRow(
                    icon: Icons.person_outline_rounded,
                    title: 'Display name',
                    value: displayName,
                    onTap: () => _editDisplayName(context, displayName),
                  ),
                  const Divider(height: 1),
                  _ProfileRow(
                    icon: Icons.badge_outlined,
                    title: 'CRESCO ID',
                    value: crescoId,
                    onTap: () => context.push('/profile/cresco-id'),
                  ),
                  const Divider(height: 1),
                  _ProfileRow(
                    icon: Icons.security_outlined,
                    title: 'Account & security',
                    value: 'Sign-in and recovery',
                    onTap: () => context.push('/profile/security'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _ProfileCard(
                children: [
                  _ProfileRow(
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    value: 'Privacy, notifications, appearance and more',
                    onTap: () => context.push('/profile/settings'),
                  ),
                  const Divider(height: 1),
                  _ProfileRow(
                    icon: Icons.shield_outlined,
                    title: 'Safety Center',
                    value: 'Protection and account safety',
                    onTap: () => context.go('/safety'),
                  ),
                ],
              ),
              if (user?.email != null) ...[
                const SizedBox(height: 18),
                _ProfileCard(
                  children: [
                    _InfoRow(icon: Icons.alternate_email_rounded, label: 'Email', value: user!.email!),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(children: children),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.icon, required this.title, required this.value, required this.onTap});
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      leading: Icon(icon, color: CrescoColors.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.chevron_right_rounded),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      leading: Icon(icon, color: CrescoColors.primary),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(value),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: CrescoColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(color: CrescoColors.primary, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}
