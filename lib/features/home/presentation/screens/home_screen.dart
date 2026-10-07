import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/cresco_brand.dart';
import '../../../../themes/app_colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedNavigationIndex = 0;
  String _selectedFilter = 'All';

  final TextEditingController _searchController = TextEditingController();

  final List<_ChatPreview> _chats = const [
    _ChatPreview(
      name: 'Alex',
      message: 'Hey! How are you?',
      time: '9:41 AM',
      category: 'Personal',
      avatarColor: Color(0xFF5B7CFA),
      initials: 'A',
    ),
    _ChatPreview(
      name: 'Mom',
      message: 'Hey when you’re free',
      time: '8:17 AM',
      category: 'Personal',
      avatarColor: Color(0xFF8B5CF6),
      initials: 'M',
    ),
    _ChatPreview(
      name: 'Study Group',
      message: 'Physics assignment due today',
      time: 'Yesterday',
      category: 'Groups',
      avatarColor: Color(0xFF0EA5E9),
      initials: 'SG',
    ),
    _ChatPreview(
      name: 'Sarah',
      message: 'Thanks! ☺',
      time: 'Yesterday',
      category: 'Personal',
      avatarColor: Color(0xFFEC4899),
      initials: 'S',
    ),
    _ChatPreview(
      name: 'CRESCO Support',
      message: 'Your account is safe and secure.',
      time: 'Tue',
      category: 'Personal',
      avatarColor: Color(0xFF2563EB),
      initials: 'C',
      verified: true,
    ),
    _ChatPreview(
      name: 'Family Group',
      message: 'Dinner at 7 pm',
      time: 'Tue',
      category: 'Groups',
      avatarColor: Color(0xFF14B8A6),
      initials: 'FG',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_ChatPreview> get _filteredChats {
    final query = _searchController.text.trim().toLowerCase();

    return _chats.where((chat) {
      final matchesFilter =
          _selectedFilter == 'All' || chat.category == _selectedFilter;

      final matchesSearch =
          query.isEmpty ||
          chat.name.toLowerCase().contains(query) ||
          chat.message.toLowerCase().contains(query);

      return matchesFilter && matchesSearch;
    }).toList();
  }

  void _onNavigationSelected(int index) {
    setState(() {
      _selectedNavigationIndex = index;
    });

    switch (index) {
      case 0:
        context.go('/home');
        break;

      case 1:
        context.go('/contacts');
        break;

      case 2:
        context.go('/discover');
        break;

      case 3:
        _showComingSoon('Safety');
        break;

      case 4:
        _showMoreMenu();
        break;
    }
  }

  void _showComingSoon(String section) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$section is coming next.'),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      ),
    );
  }

  void _showMoreMenu() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD7DCE8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'More',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF182033),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _MoreMenuItem(
                    icon: Icons.person_outline_rounded,
                    title: 'Profile',
                    subtitle: 'Manage your CRESCO profile',
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/profile');
                    },
                  ),
                  _MoreMenuItem(
                    icon: Icons.emergency_outlined,
                    title: 'Emergency',
                    subtitle: 'Emergency and offline communication',
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/emergency');
                    },
                  ),
                  _MoreMenuItem(
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    subtitle: 'Privacy, security and preferences',
                    onTap: () {
                      Navigator.pop(context);
                      _showComingSoon('Settings');
                    },
                  ),
                  _MoreMenuItem(
                    icon: Icons.shield_outlined,
                    title: 'Safety Center',
                    subtitle: 'Safety and trust controls',
                    onTap: () {
                      Navigator.pop(context);
                      _showComingSoon('Safety Center');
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

  void _showNewChatOptions() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD7DCE8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Start something new',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF182033),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _NewChatOption(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: 'New chat',
                    subtitle: 'Message someone you trust',
                    onTap: () {
                      Navigator.pop(context);
                      _showComingSoon('New chat');
                    },
                  ),
                  _NewChatOption(
                    icon: Icons.group_outlined,
                    title: 'New group',
                    subtitle: 'Start a trusted group conversation',
                    onTap: () {
                      Navigator.pop(context);
                      _showComingSoon('New group');
                    },
                  ),
                  _NewChatOption(
                    icon: Icons.person_add_alt_1_outlined,
                    title: 'Add contact',
                    subtitle: 'Connect using a CRESCO ID',
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/contacts');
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
    final filteredChats = _filteredChats;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FD),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverToBoxAdapter(
                    child: _buildSearchSection(),
                  ),
                  SliverToBoxAdapter(
                    child: _buildFilterSection(),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                    sliver: filteredChats.isEmpty
                        ? SliverToBoxAdapter(
                            child: _buildEmptySearchState(),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return _ChatTile(
                                  chat: filteredChats[index],
                                  onTap: () {
                                    _showComingSoon(
                                      filteredChats[index].name,
                                    );
                                  },
                                );
                              },
                              childCount: filteredChats.length,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFloatingActionButton(),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 18),
      decoration: const BoxDecoration(
        gradient: CrescoColors.brandGradient,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(26),
        ),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: CrescoBrand(
                compact: true,
                showMotto: false,
              ),
            ),
          ),
          Material(
            color: Colors.white.withValues(alpha: 0.16),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                context.go('/profile');
              },
              child: const Padding(
                padding: EdgeInsets.all(10),
                child: Icon(
                  Icons.person_outline_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
      child: TextField(
        controller: _searchController,
        onChanged: (_) {
          setState(() {});
        },
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search chats, people, or groups',
          hintStyle: const TextStyle(
            color: Color(0xFF8C94A7),
            fontSize: 14,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Color(0xFF687187),
          ),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(
                    Icons.close_rounded,
                    color: Color(0xFF687187),
                  ),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(
              color: CrescoColors.primary.withValues(alpha: 0.35),
              width: 1.2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
    const filters = [
      'All',
      'Personal',
      'Groups',
      'Channels',
    ];

    return SizedBox(
      height: 62,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final selected = _selectedFilter == filter;

          return ChoiceChip(
            label: Text(filter),
            selected: selected,
            onSelected: (_) {
              setState(() {
                _selectedFilter = filter;
              });
            },
            showCheckmark: false,
            labelStyle: TextStyle(
              color: selected
                  ? Colors.white
                  : const Color(0xFF596276),
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
            backgroundColor: Colors.white,
            selectedColor: CrescoColors.primary,
            side: BorderSide(
              color: selected
                  ? CrescoColors.primary
                  : const Color(0xFFE3E7EF),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 8,
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptySearchState() {
    return Container(
      margin: const EdgeInsets.only(top: 36),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 42,
            color: Color(0xFF8B94A7),
          ),
          SizedBox(height: 14),
          Text(
            'No conversations found',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Color(0xFF182033),
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Try another name, message, or filter.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF7A8396),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: FloatingActionButton(
        heroTag: 'home_new_chat_fab',
        elevation: 4,
        backgroundColor: CrescoColors.primary,
        foregroundColor: Colors.white,
        onPressed: _showNewChatOptions,
        child: const Icon(
          Icons.add_rounded,
          size: 28,
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return NavigationBar(
      selectedIndex: _selectedNavigationIndex,
      onDestinationSelected: _onNavigationSelected,
      height: 72,
      backgroundColor: Colors.white,
      elevation: 8,
      indicatorColor: CrescoColors.primary.withValues(alpha: 0.12),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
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
    );
  }
}

class _ChatPreview {
  const _ChatPreview({
    required this.name,
    required this.message,
    required this.time,
    required this.category,
    required this.avatarColor,
    required this.initials,
    this.verified = false,
  });

  final String name;
  final String message;
  final String time;
  final String category;
  final Color avatarColor;
  final String initials;
  final bool verified;
}

class _ChatTile extends StatelessWidget {
  const _ChatTile({
    required this.chat,
    required this.onTap,
  });

  final _ChatPreview chat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            child: Row(
              children: [
                _ChatAvatar(chat: chat),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              chat.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF182033),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            chat.time,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF8A92A4),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        chat.message,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF737C8F),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatAvatar extends StatelessWidget {
  const _ChatAvatar({
    required this.chat,
  });

  final _ChatPreview chat;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: 27,
          backgroundColor: chat.avatarColor.withValues(alpha: 0.14),
          child: Text(
            chat.initials,
            style: TextStyle(
              color: chat.avatarColor,
              fontSize: chat.initials.length > 1 ? 12 : 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (chat.verified)
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: 19,
              height: 19,
              decoration: BoxDecoration(
                color: CrescoColors.primary,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 2,
                ),
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 11,
              ),
            ),
          ),
      ],
    );
  }
}

class _MoreMenuItem extends StatelessWidget {
  const _MoreMenuItem({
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
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 4,
        vertical: 2,
      ),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: CrescoColors.primary.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          icon,
          color: CrescoColors.primary,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          color: Color(0xFF182033),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xFF7A8396),
        ),
      ),
      onTap: onTap,
    );
  }
}

class _NewChatOption extends StatelessWidget {
  const _NewChatOption({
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
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 4,
        vertical: 3,
      ),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          gradient: CrescoColors.brandGradient,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Icon(
          icon,
          color: Colors.white,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          color: Color(0xFF182033),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xFF7A8396),
        ),
      ),
      onTap: onTap,
    );
  }
}