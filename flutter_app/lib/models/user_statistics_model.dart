import 'package:json_annotation/json_annotation.dart';

part 'user_statistics_model.g.dart';

@JsonSerializable()
class UserStatisticsModel {
  final String id;
  final String userId;
  final int totalConnections;
  final int totalTimeSeconds;
  final int totalBytesUploaded;
  final int totalBytesDownloaded;
  final int longestConnectionSeconds;
  final String? favoriteServerId;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserStatisticsModel({
    required this.id,
    required this.userId,
    this.totalConnections = 0,
    this.totalTimeSeconds = 0,
    this.totalBytesUploaded = 0,
    this.totalBytesDownloaded = 0,
    this.longestConnectionSeconds = 0,
    this.favoriteServerId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserStatisticsModel.fromJson(Map<String, dynamic> json) =>
      _$UserStatisticsModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserStatisticsModelToJson(this);

  String get formattedTotalTime {
    final hours = totalTimeSeconds ~/ 3600;
    final minutes = (totalTimeSeconds % 3600) ~/ 60;
    if (hours > 24) {
      final days = hours ~/ 24;
      return '${days}d ${hours % 24}h';
    } else if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  String get formattedTotalData {
    final totalBytes = totalBytesUploaded + totalBytesDownloaded;
    if (totalBytes < 1024 * 1024 * 1024) {
      return '${(totalBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else if (totalBytes < 1024 * 1024 * 1024 * 1024) {
      return '${(totalBytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    } else {
      return '${(totalBytes / (1024 * 1024 * 1024 * 1024)).toStringAsFixed(2)} TB';
    }
  }

  UserStatisticsModel copyWith({
    String? id,
    String? userId,
    int? totalConnections,
    int? totalTimeSeconds,
    int? totalBytesUploaded,
    int? totalBytesDownloaded,
    int? longestConnectionSeconds,
    String? favoriteServerId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserStatisticsModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      totalConnections: totalConnections ?? this.totalConnections,
      totalTimeSeconds: totalTimeSeconds ?? this.totalTimeSeconds,
      totalBytesUploaded: totalBytesUploaded ?? this.totalBytesUploaded,
      totalBytesDownloaded: totalBytesDownloaded ?? this.totalBytesDownloaded,
      longestConnectionSeconds: longestConnectionSeconds ?? this.longestConnectionSeconds,
      favoriteServerId: favoriteServerId ?? this.favoriteServerId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
