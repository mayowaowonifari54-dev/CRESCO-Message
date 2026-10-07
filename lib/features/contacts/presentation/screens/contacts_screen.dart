import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/cresco_brand.dart';
import '../../../../themes/app_colors.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String? _myCrescoId;
  bool _isLoadingCrescoId = true;

  @override
  void initState() {
    super.initState();
    _loadMyCrescoId();
  }

  Future<void> _loadMyCrescoId() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (mounted) {
        setState(() {
          _isLoadingCrescoId = false;
        });
      }
      return;
    }

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('cresco_profiles')
          .doc(user.uid)
          .get();

      final data = snapshot.data();
      final crescoId = data?['crescoId'] as String?;

      if (!mounted) return;

      setState(() {
        _myCrescoId = crescoId;
        _isLoadingCrescoId = false;
      });
    } catch (error) {
      debugPrint('ContactsScreen: Failed to load CRESCO ID: $error');

      if (!mounted) return;

      setState(() {
        _isLoadingCrescoId = false;
      });
    }
  }

  final List<_ContactPreview> _contacts = const [
    _ContactPreview(
      name: 'Alex',
      crescoId: 'CR-ALEX2026',
      relationship: 'Friend',
      initials: 'A',
      isOnline: true,
      isTrusted: true,
    ),
    _ContactPreview(
      name: 'Mom',
      crescoId: 'CR-MOM2026',
      relationship: 'Family',
      initials: 'M',
      isOnline: true,
      isTrusted: true,
    ),
    _ContactPreview(
      name: 'Sarah',
      crescoId: 'CR-SARAH26',
      relationship: 'Friend',
      initials: 'S',
      isOnline: false,
      isTrusted: true,
    ),
    _ContactPreview(
      name: 'David',
      crescoId: 'CR-DAVID26',
      relationship: 'Classmate',
      initials: 'D',
      isOnline: false,
      isTrusted: true,
    ),
    _ContactPreview(
      name: 'CRESCO Support',
      crescoId: 'CR-SUPPORT',
      relationship: 'Official',
      initials: 'C',
      isOnline: true,
      isTrusted: true,
      isOfficial: true,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_ContactPreview> get _filteredContacts {
    final query = _searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return _contacts;
    }

    return _contacts.where((contact) {
      return contact.name.toLowerCase().contains(query) ||
          contact.crescoId.toLowerCase().contains(query) ||
          contact.relationship.toLowerCase().contains(query);
    }).toList();
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
  }

  void _showAddContactSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              24 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Add Contact',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Connect with someone using their CRESCO ID.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.65),
                  ),
                ),
                const SizedBox(height: 20),
                _AddContactOption(
                  icon: Icons.badge_rounded,
                  title: 'Add by CRESCO ID',
                  subtitle: 'Enter a person\'s CRESCO ID',
                  onTap: () {
                    Navigator.of(context).pop();
                    _showCrescoIdDialog();
                  },
                ),
                const SizedBox(height: 10),
                _AddContactOption(
                  icon: Icons.qr_code_scanner_rounded,
                  title: 'Scan CRESCO ID',
                  subtitle: 'Scan a CRESCO ID QR code',
                  onTap: () {
                    Navigator.of(context).pop();
                    _showComingSoon('CRESCO ID scanning');
                  },
                ),
                const SizedBox(height: 10),
                _AddContactOption(
                  icon: Icons.person_search_rounded,
                  title: 'Find People',
                  subtitle: 'Discover people through approved connections',
                  onTap: () {
                    Navigator.of(context).pop();
                    _showComingSoon('People discovery');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showCrescoIdDialog() {
    final controller = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add by CRESCO ID'),
          content: TextField(
            controller: controller,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              hintText: 'CR-XXXXXXXX',
              labelText: 'CRESCO ID',
              prefixIcon: const Icon(Icons.badge_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _showComingSoon('Contact requests');
              },
              child: const Text('Continue'),
            ),
          ],
        );
      },
    ).whenComplete(controller.dispose);
  }

  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature will be connected in the next phase.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showContactOptions(_ContactPreview contact) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              4,
              20,
              24 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _LargeContactAvatar(contact: contact),
                const SizedBox(height: 12),
                Text(
                  contact.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  contact.crescoId,
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.58),
                  ),
                ),
                const SizedBox(height: 20),
                _ContactAction(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'Message',
                  onTap: () {
                    Navigator.of(context).pop();
                    _showComingSoon('Messaging');
                  },
                ),
                _ContactAction(
                  icon: Icons.person_outline_rounded,
                  title: 'View Profile',
                  onTap: () {
                    Navigator.of(context).pop();
                    _showComingSoon('Contact profiles');
                  },
                ),
                _ContactAction(
                  icon: Icons.block_outlined,
                  title: 'Block Contact',
                  destructive: true,
                  onTap: () {
                    Navigator.of(context).pop();
                    _showComingSoon('Contact blocking');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _onNavigationSelected(int index) {
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        // Already on Contacts.
        break;
      case 2:
        context.go('/discover');
        break;
      case 3:
        _showComingSoon('Safety Center');
        break;
      case 4:
        _showMoreSheet();
        break;
    }
  }

  void _showMoreSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'More',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                _MoreMenuItem(
                  icon: Icons.person_outline_rounded,
                  title: 'Profile',
                  onTap: () {
                    Navigator.of(context).pop();
                    context.go('/profile');
                  },
                ),
                _MoreMenuItem(
                  icon: Icons.emergency_outlined,
                  title: 'Emergency',
                  onTap: () {
                    Navigator.of(context).pop();
                    context.go('/emergency');
                  },
                ),
                _MoreMenuItem(
                  icon: Icons.shield_outlined,
                  title: 'Safety Center',
                  onTap: () {
                    Navigator.of(context).pop();
                    _showComingSoon('Safety Center');
                  },
                ),
                _MoreMenuItem(
                  icon: Icons.settings_outlined,
                  title: 'Settings',
                  onTap: () {
                    Navigator.of(context).pop();
                    _showComingSoon('Settings');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? colors.surface : const Color(0xFFF6F8FC),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: _buildBody(context),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 1,
        onDestinationSelected: _onNavigationSelected,
        backgroundColor: colors.surface,
        elevation: 3,
        indicatorColor: CrescoColors.primary.withValues(alpha: 0.14),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Chats',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_rounded),
            label: 'Contacts',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(Icons.shield_rounded),
            label: 'Safety',
          ),
          NavigationDestination(
            icon: Icon(Icons.more_horiz_rounded),
            selectedIcon: Icon(Icons.more_horiz_rounded),
            label: 'More',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddContactSheet,
        backgroundColor: CrescoColors.primary,
        foregroundColor: Colors.white,
        elevation: 5,
        child: const Icon(Icons.person_add_alt_1_rounded),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      decoration: BoxDecoration(
        gradient: CrescoColors.brandGradient,
        boxShadow: [
          BoxShadow(
            color: CrescoColors.primary.withValues(alpha: 0.16),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CrescoBrand(
                compact: true,
                showMotto: false,
              ),
              const Spacer(),
              Material(
                color: Colors.white.withValues(alpha: 0.14),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => context.go('/profile'),
                  child: const Padding(
                    padding: EdgeInsets.all(9),
                    child: Icon(
                      Icons.person_outline_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Contacts',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'People you trust and connect with.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final filteredContacts = _filteredContacts;
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 110),
      children: [
        _buildSearchField(context),
        const SizedBox(height: 16),
        _buildMyCrescoIdCard(context),
        const SizedBox(height: 24),
        Row(
          children: [
            const Text(
              'Your Contacts',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            Text(
              '${filteredContacts.length}',
              style: TextStyle(
                color: colors.onSurface.withValues(alpha: 0.55),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (filteredContacts.isEmpty)
          _buildEmptySearchState(context)
        else
          ...filteredContacts.map(
            (contact) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _ContactTile(
                contact: contact,
                onTap: () => _showContactOptions(contact),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSearchField(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return TextField(
      controller: _searchController,
      onChanged: _onSearchChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search contacts or CRESCO ID',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  _searchController.clear();
                  _onSearchChanged('');
                },
                icon: const Icon(Icons.close_rounded),
              )
            : null,
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: BorderSide(
            color: colors.outline.withValues(alpha: 0.10),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: BorderSide(
            color: CrescoColors.primary.withValues(alpha: 0.55),
            width: 1.3,
          ),
        ),
      ),
    );
  }

  Widget _buildMyCrescoIdCard(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            CrescoColors.primary.withValues(alpha: 0.10),
            CrescoColors.primary.withValues(alpha: 0.035),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: CrescoColors.primary.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: CrescoColors.brandGradient,
              boxShadow: [
                BoxShadow(
                  color: CrescoColors.primary.withValues(alpha: 0.18),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Icon(
              Icons.badge_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your CRESCO ID',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                if (_isLoadingCrescoId)
                  const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  Text(
                    _myCrescoId ?? 'CRESCO ID unavailable',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                const SizedBox(height: 3),
                const Text(
                  'Share this instead of your phone number.',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Copy CRESCO ID',
            onPressed: _myCrescoId == null
                ? null
                : () async {
                    await Clipboard.setData(
                      ClipboardData(text: _myCrescoId!),
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('CRESCO ID copied.'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
            icon: Icon(
              Icons.copy_rounded,
              color: colors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptySearchState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colors.outline.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: CrescoColors.primary.withValues(alpha: 0.08),
            ),
            child: Icon(
              Icons.person_search_rounded,
              size: 32,
              color: CrescoColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No contacts found',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Try another name or CRESCO ID.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: colors.onSurface.withValues(alpha: 0.58),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactPreview {
  const _ContactPreview({
    required this.name,
    required this.crescoId,
    required this.relationship,
    required this.initials,
    required this.isOnline,
    required this.isTrusted,
    this.isOfficial = false,
  });

  final String name;
  final String crescoId;
  final String relationship;
  final String initials;
  final bool isOnline;
  final bool isTrusted;
  final bool isOfficial;
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.contact,
    required this.onTap,
  });

  final _ContactPreview contact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          child: Row(
            children: [
              Stack(
                children: [
                  _ContactAvatar(contact: contact),
                  if (contact.isOnline)
                    Positioned(
                      right: 1,
                      bottom: 1,
                      child: Container(
                        width: 13,
                        height: 13,
                        decoration: BoxDecoration(
                          color: const Color(0xFF31B66F),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colors.surface,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            contact.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (contact.isOfficial) ...[
                          const SizedBox(width: 5),
                          Icon(
                            Icons.verified_rounded,
                            size: 16,
                            color: CrescoColors.primary,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      contact.relationship,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurface.withValues(alpha: 0.58),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      contact.crescoId,
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.onSurface.withValues(alpha: 0.42),
                        letterSpacing: 0.25,
                      ),
                    ),
                  ],
                ),
              ),
              if (contact.isTrusted)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: CrescoColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        size: 13,
                        color: CrescoColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Trusted',
                        style: TextStyle(
                          color: CrescoColors.primary,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(width: 3),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.onSurface.withValues(alpha: 0.35),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactAvatar extends StatelessWidget {
  const _ContactAvatar({
    required this.contact,
  });

  final _ContactPreview contact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: contact.isOfficial
            ? CrescoColors.brandGradient
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  CrescoColors.primary.withValues(alpha: 0.18),
                  CrescoColors.primary.withValues(alpha: 0.07),
                ],
              ),
      ),
      child: Center(
        child: Text(
          contact.initials,
          style: TextStyle(
            color: contact.isOfficial
                ? Colors.white
                : CrescoColors.primary,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _LargeContactAvatar extends StatelessWidget {
  const _LargeContactAvatar({
    required this.contact,
  });

  final _ContactPreview contact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: contact.isOfficial
            ? CrescoColors.brandGradient
            : LinearGradient(
                colors: [
                  CrescoColors.primary.withValues(alpha: 0.20),
                  CrescoColors.primary.withValues(alpha: 0.08),
                ],
              ),
      ),
      child: Center(
        child: Text(
          contact.initials,
          style: TextStyle(
            color: contact.isOfficial
                ? Colors.white
                : CrescoColors.primary,
            fontSize: 25,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _AddContactOption extends StatelessWidget {
  const _AddContactOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: CrescoColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: CrescoColors.primary,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurface.withValues(alpha: 0.58),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.onSurface.withValues(alpha: 0.38),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactAction extends StatelessWidget {
  const _ContactAction({
    required this.icon,
    required this.title,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Icon(
        icon,
        color: destructive ? colors.error : colors.primary,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: destructive ? colors.error : null,
        ),
      ),
    );
  }
}

class _MoreMenuItem extends StatelessWidget {
  const _MoreMenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Icon(icon),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
    );
  }
}