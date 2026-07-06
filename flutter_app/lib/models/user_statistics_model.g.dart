// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_statistics_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserStatisticsModel _$UserStatisticsModelFromJson(Map<String, dynamic> json) =>
    UserStatisticsModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      totalConnections: json['total_connections'] as int? ?? 0,
      totalTimeSeconds: json['total_time_seconds'] as int? ?? 0,
      totalBytesUploaded: json['total_bytes_uploaded'] as int? ?? 0,
      totalBytesDownloaded: json['total_bytes_downloaded'] as int? ?? 0,
      longestConnectionSeconds: json['longest_connection_seconds'] as int? ?? 0,
      favoriteServerId: json['favorite_server_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$UserStatisticsModelToJson(UserStatisticsModel instance) =>
    {
      'id': instance.id,
      'user_id': instance.userId,
      'total_connections': instance.totalConnections,
      'total_time_seconds': instance.totalTimeSeconds,
      'total_bytes_uploaded': instance.totalBytesUploaded,
      'total_bytes_downloaded': instance.totalBytesDownloaded,
      'longest_connection_seconds': instance.longestConnectionSeconds,
      'favorite_server_id': instance.favoriteServerId,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
