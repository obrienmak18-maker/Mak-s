// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connection_history_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConnectionHistoryModel _$ConnectionHistoryModelFromJson(
        Map<String, dynamic> json) =>
    ConnectionHistoryModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      serverId: json['server_id'] as String?,
      profileId: json['profile_id'] as String?,
      connectedAt: DateTime.parse(json['connected_at'] as String),
      disconnectedAt: json['disconnected_at'] != null
          ? DateTime.parse(json['disconnected_at'] as String)
          : null,
      durationSeconds: json['duration_seconds'] as int?,
      bytesUploaded: json['bytes_uploaded'] as int? ?? 0,
      bytesDownloaded: json['bytes_downloaded'] as int? ?? 0,
      avgPingMs: json['avg_ping_ms'] as int?,
      disconnectReason: json['disconnect_reason'] as String?,
      clientIp: json['client_ip'] as String?,
      clientCountry: json['client_country'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$ConnectionHistoryModelToJson(
        ConnectionHistoryModel instance) =>
    {
      'id': instance.id,
      'user_id': instance.userId,
      'server_id': instance.serverId,
      'profile_id': instance.profileId,
      'connected_at': instance.connectedAt.toIso8601String(),
      'disconnected_at': instance.disconnectedAt?.toIso8601String(),
      'duration_seconds': instance.durationSeconds,
      'bytes_uploaded': instance.bytesUploaded,
      'bytes_downloaded': instance.bytesDownloaded,
      'avg_ping_ms': instance.avgPingMs,
      'disconnect_reason': instance.disconnectReason,
      'client_ip': instance.clientIp,
      'client_country': instance.clientCountry,
      'created_at': instance.createdAt.toIso8601String(),
    };
