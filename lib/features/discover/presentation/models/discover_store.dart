import 'package:flutter/material.dart';

import 'discover_models.dart';

class DiscoverStore extends ChangeNotifier {
  DiscoverStore._() {
    _channels.addAll(_officialChannels());
  }

  static final DiscoverStore instance = DiscoverStore._();

  final List<DiscoverChannel> _channels = <DiscoverChannel>[];

  List<DiscoverChannel> get channels => List.unmodifiable(_channels);

  DiscoverChannel? channelById(String id) {
    for (final channel in _channels) {
      if (channel.id == id) return channel;
    }
    return null;
  }

  void toggleJoined(DiscoverChannel channel) {
    channel.isJoined = !channel.isJoined;
    channel.memberCount += channel.isJoined ? 1 : -1;
    if (channel.memberCount < 0) channel.memberCount = 0;
    notifyListeners();
  }

  void addPost({
    required DiscoverChannel channel,
    required String message,
  }) {
    final trimmed = message.trim();
    if (trimmed.isEmpty) return;

    channel.posts.add(
      DiscoverPost(
        authorName: 'You',
        message: trimmed,
        timeLabel: 'Now',
      ),
    );
    notifyListeners();
  }

  DiscoverChannel createChannel({
    required String name,
    required String description,
    required String category,
  }) {
    final cleanName = name.trim();
    final id = 'user_${DateTime.now().microsecondsSinceEpoch}';
    final initials = _initialsFor(cleanName);

    final channel = DiscoverChannel(
      id: id,
      name: cleanName,
      description: description.trim(),
      category: category,
      initials: initials,
      color: _channelColor(_channels.length),
      isJoined: true,
      memberCount: 1,
      posts: <DiscoverPost>[
        DiscoverPost(
          authorName: 'You',
          message: 'Welcome to $cleanName.',
          timeLabel: 'Now',
        ),
      ],
    );

    _channels.insert(0, channel);
    notifyListeners();
    return channel;
  }

  static List<DiscoverChannel> _officialChannels() {
    return <DiscoverChannel>[
      DiscoverChannel(
        id: 'cresco_updates',
        name: 'CRESCO Updates',
        description:
            'Official product updates, new features, release notes and important announcements from CRESCO Message.',
        category: 'Official',
        initials: 'C',
        color: const Color(0xFF3157D5),
        isOfficial: true,
        isJoined: true,
        memberCount: 1240,
        posts: <DiscoverPost>[
          DiscoverPost(
            authorName: 'CRESCO Message',
            message:
                'Welcome to the official CRESCO Updates channel. Product news, feature updates and important announcements will appear here first.',
            timeLabel: 'Today',
            isOfficial: true,
          ),
          DiscoverPost(
            authorName: 'CRESCO Message',
            message:
                'CRESCO is building a communication experience around privacy, trusted connections, age-aware safety and reliable communication.',
            timeLabel: 'Yesterday',
            isOfficial: true,
          ),
        ],
      ),
      DiscoverChannel(
        id: 'cresco_safety',
        name: 'CRESCO Safety',
        description:
            'Safety guidance, privacy updates, Trust Intelligence information and important security notices.',
        category: 'Safety',
        initials: 'S',
        color: const Color(0xFF187A68),
        isOfficial: true,
        isJoined: false,
        memberCount: 864,
        posts: <DiscoverPost>[
          DiscoverPost(
            authorName: 'CRESCO Safety',
            message:
                'This channel will publish practical safety guidance and explain how CRESCO safety controls work.',
            timeLabel: 'Today',
            isOfficial: true,
          ),
        ],
      ),
      DiscoverChannel(
        id: 'cresco_support',
        name: 'CRESCO Help & Support',
        description:
            'Official help, service notices and guidance for using CRESCO Message.',
        category: 'Support',
        initials: '?',
        color: const Color(0xFF6A45C7),
        isOfficial: true,
        isJoined: false,
        memberCount: 532,
        posts: <DiscoverPost>[
          DiscoverPost(
            authorName: 'CRESCO Support',
            message:
                'Welcome. Use this channel for official service information and product guidance.',
            timeLabel: 'Today',
            isOfficial: true,
          ),
        ],
      ),
      DiscoverChannel(
        id: 'cresco_features',
        name: 'CRESCO Features',
        description:
            'See what is being built, understand new capabilities and follow the evolution of CRESCO Message.',
        category: 'Technology',
        initials: 'F',
        color: const Color(0xFF8B4DB8),
        isOfficial: true,
        isJoined: false,
        memberCount: 706,
        posts: <DiscoverPost>[
          DiscoverPost(
            authorName: 'CRESCO Message',
            message:
                'Follow this channel for feature previews and explanations of how new CRESCO capabilities work.',
            timeLabel: 'Today',
            isOfficial: true,
          ),
        ],
      ),
    ];
  }

  static String _initialsFor(String value) {
    final words = value
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();

    if (words.isEmpty) return 'C';
    if (words.length == 1) {
      return words.first.substring(0, 1).toUpperCase();
    }
    return '${words.first.substring(0, 1)}${words.last.substring(0, 1)}'
        .toUpperCase();
  }

  static Color _channelColor(int index) {
    const colors = <Color>[
      Color(0xFF3157D5),
      Color(0xFF187A68),
      Color(0xFF6A45C7),
      Color(0xFF8B4DB8),
      Color(0xFFB36B25),
      Color(0xFF236E9A),
    ];
    return colors[index % colors.length];
  }
}
