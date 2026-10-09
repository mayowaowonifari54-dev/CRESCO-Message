import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/cresco_language.dart';
import '../../../../core/localization/cresco_locale_controller.dart';
import '../../../../themes/app_colors.dart';
import '../../services/profile_settings_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final ProfileSettingsService _service = ProfileSettingsService.instance;
  String _languageCode = 'en';
  bool _messageNotifications = true;
  bool _discoverNotifications = true;
  bool _safetyAlerts = true;
  bool _readReceipts = true;
  bool _showOnlineStatus = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await CrescoLocaleController.instance.initialize();
    final language = await _service.loadLanguageCode();
    final values = await Future.wait<bool>([
      _service.loadBool('cresco_message_notifications'),
      _service.loadBool('cresco_discover_notifications'),
      _service.loadBool('cresco_safety_alerts'),
      _service.loadBool('cresco_read_receipts'),
      _service.loadBool('cresco_show_online_status'),
    ]);
    if (!mounted) return;
    setState(() {
      _languageCode = language;
      _messageNotifications = values[0];
      _discoverNotifications = values[1];
      _safetyAlerts = values[2];
      _readReceipts = values[3];
      _showOnlineStatus = values[4];
      _loading = false;
    });
  }

  Future<void> _toggle(String key, bool value) async {
    await _service.saveBool(key, value);
  }

  Future<void> _signOut() async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You can sign back in using your existing CRESCO authentication method.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sign out')),
        ],
      ),
    );
    if (shouldSignOut != true) return;
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final language = CrescoLanguage.fromCode(_languageCode);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back_rounded)),
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
        children: [
          const _SectionLabel('Account'),
          _SettingsCard(children: [
            _SettingsRow(icon: Icons.badge_outlined, title: 'CRESCO ID', subtitle: 'Your permanent communication identity', onTap: () => context.push('/profile/cresco-id')),
            const Divider(height: 1),
            _SettingsRow(icon: Icons.devices_outlined, title: 'Devices', subtitle: 'Review authorized devices', onTap: () => context.push('/profile/devices')),
            const Divider(height: 1),
            _SettingsRow(icon: Icons.lock_outline_rounded, title: 'Sign-in & recovery', subtitle: 'Manage how you access your account', onTap: () => context.push('/profile/security')),
          ]),
          const SizedBox(height: 22),
          const _SectionLabel('Privacy'),
          _SettingsCard(children: [
            _SettingsRow(icon: Icons.privacy_tip_outlined, title: 'Privacy Center', subtitle: 'Control discovery, contact and visibility', onTap: () => context.push('/profile/privacy')),
            const Divider(height: 1),
            _SettingsRow(icon: Icons.visibility_outlined, title: 'Read receipts', subtitle: 'Let contacts know when you have read messages', trailing: Switch(value: _readReceipts, onChanged: (value) async { setState(() => _readReceipts = value); await _toggle('cresco_read_receipts', value); })),
            const Divider(height: 1),
            _SettingsRow(icon: Icons.circle_outlined, title: 'Online status', subtitle: 'Show when you are active', trailing: Switch(value: _showOnlineStatus, onChanged: (value) async { setState(() => _showOnlineStatus = value); await _toggle('cresco_show_online_status', value); })),
          ]),
          const SizedBox(height: 22),
          const _SectionLabel('Notifications'),
          _SettingsCard(children: [
            _SettingsRow(icon: Icons.chat_bubble_outline_rounded, title: 'Message notifications', subtitle: 'New message alerts', trailing: Switch(value: _messageNotifications, onChanged: (value) async { setState(() => _messageNotifications = value); await _toggle('cresco_message_notifications', value); })),
            const Divider(height: 1),
            _SettingsRow(icon: Icons.campaign_outlined, title: 'Discover notifications', subtitle: 'Updates from channels you follow', trailing: Switch(value: _discoverNotifications, onChanged: (value) async { setState(() => _discoverNotifications = value); await _toggle('cresco_discover_notifications', value); })),
            const Divider(height: 1),
            _SettingsRow(icon: Icons.shield_outlined, title: 'Safety alerts', subtitle: 'Important security and safety notices', trailing: Switch(value: _safetyAlerts, onChanged: (value) async { setState(() => _safetyAlerts = value); await _toggle('cresco_safety_alerts', value); })),
          ]),
          const SizedBox(height: 22),
          const _SectionLabel('Appearance & language'),
          _SettingsCard(children: [
            _SettingsRow(icon: Icons.language_rounded, title: 'Language', subtitle: language.nativeName, onTap: () async { await context.push('/profile/language'); if (!mounted) return; setState(() { _languageCode = CrescoLocaleController.instance.locale.languageCode; }); }),
            const Divider(height: 1),
            _SettingsRow(icon: Icons.palette_outlined, title: 'Appearance', subtitle: 'Theme and display preferences', onTap: () => context.push('/profile/appearance')),
          ]),
          const SizedBox(height: 22),
          const _SectionLabel('Safety'),
          _SettingsCard(children: [
            _SettingsRow(icon: Icons.shield_outlined, title: 'Safety Center', subtitle: 'Trust, blocking, reports and appeals', onTap: () => context.go('/safety')),
            const Divider(height: 1),
            _SettingsRow(icon: Icons.family_restroom_outlined, title: 'Family & Guardian', subtitle: 'Protected relationship and controls', onTap: () => context.push('/profile/family')),
          ]),
          const SizedBox(height: 22),
          _SettingsCard(children: [
            _SettingsRow(icon: Icons.logout_rounded, title: 'Sign out', subtitle: 'Sign out of this device', titleColor: Colors.red, iconColor: Colors.red, onTap: _signOut),
          ]),
          const SizedBox(height: 22),
          Center(child: Text('CRESCO Message • v0.1.0', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.48), fontSize: 12))),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.fromLTRB(4, 0, 4, 9), child: Text(text.toUpperCase(), style: TextStyle(fontSize: 12, letterSpacing: 0.9, fontWeight: FontWeight.w800, color: CrescoColors.primary)));
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Container(decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(22), border: Border.all(color: Theme.of(context).colorScheme.outlineVariant)), child: Column(children: children));
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({required this.icon, required this.title, required this.subtitle, this.onTap, this.trailing, this.titleColor, this.iconColor});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? titleColor;
  final Color? iconColor;
  @override
  Widget build(BuildContext context) => ListTile(onTap: onTap, contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5), leading: Icon(icon, color: iconColor ?? CrescoColors.primary), title: Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: titleColor)), subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis), trailing: trailing ?? (onTap == null ? null : const Icon(Icons.chevron_right_rounded)));
}
