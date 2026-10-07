import 'package:flutter/material.dart';

class DiscoverPost {
  DiscoverPost({
    required this.authorName,
    required this.message,
    required this.timeLabel,
    this.isOfficial = false,
  });

  final String authorName;
  final String message;
  final String timeLabel;
  final bool isOfficial;
}

class DiscoverChannel {
  DiscoverChannel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.initials,
    required this.color,
    this.isOfficial = false,
    this.isJoined = false,
    this.memberCount = 0,
    List<DiscoverPost>? posts,
  }) : posts = posts ?? <DiscoverPost>[];

  final String id;
  String name;
  String description;
  String category;
  String initials;
  Color color;
  bool isOfficial;
  bool isJoined;
  int memberCount;
  final List<DiscoverPost> posts;
}
