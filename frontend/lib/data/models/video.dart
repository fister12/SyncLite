class Video {
  final String videoId;
  final String title;
  final String description;
  final String thumbnailUrl;
  final String channelId;
  final String channelTitle;
  final DateTime publishedAt;
  final int durationSeconds;
  final int viewCount;
  final int likeCount;
  final String? categoryId;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Video({
    required this.videoId,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.channelId,
    required this.channelTitle,
    required this.publishedAt,
    required this.durationSeconds,
    this.viewCount = 0,
    this.likeCount = 0,
    this.categoryId,
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory Video.fromJson(Map<String, dynamic> json) {
    return Video(
      videoId: json['videoId'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      thumbnailUrl: json['thumbnailUrl'] as String,
      channelId: json['channelId'] as String,
      channelTitle: json['channelTitle'] as String,
      publishedAt: DateTime.parse(json['publishedAt'] as String),
      durationSeconds: json['durationSeconds'] as int,
      viewCount: json['viewCount'] as int? ?? 0,
      likeCount: json['likeCount'] as int? ?? 0,
      categoryId: json['categoryId'] as String?,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'videoId': videoId,
      'title': title,
      'description': description,
      'thumbnailUrl': thumbnailUrl,
      'channelId': channelId,
      'channelTitle': channelTitle,
      'publishedAt': publishedAt.toIso8601String(),
      'durationSeconds': durationSeconds,
      'viewCount': viewCount,
      'likeCount': likeCount,
      'categoryId': categoryId,
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  String get formattedDuration {
    final duration = Duration(seconds: durationSeconds);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }
}

class VideoProgress {
  final String id;
  final String userId;
  final String videoId;
  final int positionSeconds;
  final double completedPercent;
  final bool isCompleted;
  final bool synced;
  final DateTime createdAt;
  final DateTime updatedAt;

  const VideoProgress({
    required this.id,
    required this.userId,
    required this.videoId,
    this.positionSeconds = 0,
    this.completedPercent = 0.0,
    this.isCompleted = false,
    this.synced = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory VideoProgress.fromJson(Map<String, dynamic> json) {
    return VideoProgress(
      id: json['id'] as String,
      userId: json['userId'] as String,
      videoId: json['videoId'] as String,
      positionSeconds: json['positionSeconds'] as int? ?? 0,
      completedPercent: (json['completedPercent'] as num?)?.toDouble() ?? 0.0,
      isCompleted: json['isCompleted'] as bool? ?? false,
      synced: json['synced'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'videoId': videoId,
      'positionSeconds': positionSeconds,
      'completedPercent': completedPercent,
      'isCompleted': isCompleted,
      'synced': synced,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  VideoProgress copyWith({
    String? id,
    String? userId,
    String? videoId,
    int? positionSeconds,
    double? completedPercent,
    bool? isCompleted,
    bool? synced,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VideoProgress(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      videoId: videoId ?? this.videoId,
      positionSeconds: positionSeconds ?? this.positionSeconds,
      completedPercent: completedPercent ?? this.completedPercent,
      isCompleted: isCompleted ?? this.isCompleted,
      synced: synced ?? this.synced,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}