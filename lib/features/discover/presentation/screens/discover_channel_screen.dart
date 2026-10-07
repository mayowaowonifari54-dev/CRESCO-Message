import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/cresco_brand.dart';
import '../../../../themes/app_colors.dart';
import '../models/discover_models.dart';
import '../models/discover_store.dart';

class DiscoverChannelScreen extends StatefulWidget {
  const DiscoverChannelScreen({
    super.key,
    required this.channelId,
  });

  final String channelId;

  @override
  State<DiscoverChannelScreen> createState() => _DiscoverChannelScreenState();
}

class _DiscoverChannelScreenState extends State<DiscoverChannelScreen> {
  final TextEditingController _messageController = TextEditingController();

  DiscoverStore get _store => DiscoverStore.instance;

  DiscoverChannel? get _channel => _store.channelById(widget.channelId);

  @override
  void initState() {
    super.initState();
    _store.addListener(_storeChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_storeChanged);
    _messageController.dispose();
    super.dispose();
  }

  void _storeChanged() {
    if (mounted) setState(() {});
  }

  void _sendMessage() {
    final channel = _channel;
    final message = _messageController.text.trim();

    if (channel == null || message.isEmpty) return;

    if (!channel.isJoined) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Join this channel before sending messages.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    _store.addPost(channel: channel, message: message);
    _messageController.clear();
    FocusScope.of(context).unfocus();
  }

  void _toggleJoin() {
    final channel = _channel;
    if (channel == null) return;
    _store.toggleJoined(channel);
  }

  @override
  Widget build(BuildContext context) {
    final channel = _channel;
    final colors = Theme.of(context).colorScheme;

    if (channel == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Discover Channel')),
        body: const Center(child: Text('This channel is no longer available.')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        backgroundColor: colors.surface,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const CrescoBrand(compact: true),
        actions: [
          IconButton(
            tooltip: 'Channel options',
            onPressed: () => _showChannelOptions(channel),
            icon: const Icon(Icons.more_vert_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _buildChannelHeader(context, channel),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                  sliver: SliverList.separated(
                    itemCount: channel.posts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return _buildPost(context, channel.posts[index]);
                    },
                  ),
                ),
              ],
            ),
          ),
          _buildComposer(context, channel),
        ],
      ),
    );
  }

  Widget _buildChannelHeader(BuildContext context, DiscoverChannel channel) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          bottom: BorderSide(
            color: colors.outline.withValues(alpha: 0.08),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ChannelAvatar(channel: channel, size: 68),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            channel.name,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (channel.isOfficial) ...[
                          const SizedBox(width: 5),
                          Icon(
                            Icons.verified_rounded,
                            color: CrescoColors.primary,
                            size: 18,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${_formatCount(channel.memberCount)} members · ${channel.category}',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: colors.onSurface.withValues(alpha: 0.55),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            channel.description,
            style: TextStyle(
              fontSize: 14,
              height: 1.45,
              color: colors.onSurface.withValues(alpha: 0.72),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton.icon(
              onPressed: _toggleJoin,
              icon: Icon(
                channel.isJoined
                    ? Icons.check_rounded
                    : Icons.add_rounded,
              ),
              label: Text(channel.isJoined ? 'Joined' : 'Join channel'),
              style: FilledButton.styleFrom(
                backgroundColor: channel.isJoined
                    ? colors.surfaceContainerHighest
                    : CrescoColors.primary,
                foregroundColor: channel.isJoined
                    ? colors.onSurface
                    : Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPost(BuildContext context, DiscoverPost post) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outline.withValues(alpha: 0.07),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _PostAvatar(name: post.authorName, isOfficial: post.isOfficial),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            post.authorName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (post.isOfficial) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.verified_rounded,
                            size: 15,
                            color: CrescoColors.primary,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      post.timeLabel,
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.onSurface.withValues(alpha: 0.48),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            post.message,
            style: const TextStyle(
              fontSize: 14,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComposer(BuildContext context, DiscoverChannel channel) {
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(
            top: BorderSide(
              color: colors.outline.withValues(alpha: 0.08),
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                enabled: channel.isJoined,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(
                  hintText: channel.isJoined
                      ? 'Write a message...'
                      : 'Join this channel to message',
                  filled: true,
                  fillColor: colors.surfaceContainerHighest.withValues(alpha: 0.55),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: channel.isJoined
                  ? CrescoColors.primary
                  : colors.surfaceContainerHighest,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: channel.isJoined ? _sendMessage : _toggleJoin,
                customBorder: const CircleBorder(),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Icon(
                    channel.isJoined ? Icons.send_rounded : Icons.add_rounded,
                    color: channel.isJoined ? Colors.white : colors.onSurface,
                    size: 21,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showChannelOptions(DiscoverChannel channel) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (sheetContext) {
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            24 + MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.share_outlined),
                title: const Text('Share channel'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Channel sharing will be connected later.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
              if (!channel.isOfficial)
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Manage channel'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Channel management will be connected later.'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return '$count';
  }
}

class _ChannelAvatar extends StatelessWidget {
  const _ChannelAvatar({
    required this.channel,
    required this.size,
  });

  final DiscoverChannel channel;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: channel.color,
        boxShadow: [
          BoxShadow(
            color: channel.color.withValues(alpha: 0.22),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: channel.isOfficial && channel.initials == 'C'
          ? const Icon(Icons.chat_bubble_rounded, color: Colors.white, size: 30)
          : Text(
              channel.initials,
              style: TextStyle(
                color: Colors.white,
                fontSize: size * 0.32,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}

class _PostAvatar extends StatelessWidget {
  const _PostAvatar({
    required this.name,
    required this.isOfficial,
  });

  final String name;
  final bool isOfficial;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? 'C' : name.trim()[0].toUpperCase();

    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isOfficial ? CrescoColors.brandGradient : null,
        color: isOfficial ? null : CrescoColors.primary.withValues(alpha: 0.12),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          color: isOfficial ? Colors.white : CrescoColors.primary,
          fontWeight: FontWeight.w800,
          fontSize: 14,
        ),
      ),
    );
  }
}
