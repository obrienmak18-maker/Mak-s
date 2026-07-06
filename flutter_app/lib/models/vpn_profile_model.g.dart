// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vpn_profile_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VpnProfileModel _$VpnProfileModelFromJson(Map<String, dynamic> json) =>
    VpnProfileModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      serverId: json['server_id'] as String?,
      protocol: json['protocol'] as String? ?? 'wireguard',
      configData: Map<String, dynamic>.from(json['config_data'] as Map? ?? {}),
      isFavorite: json['is_favorite'] as bool? ?? false,
      lastUsedAt: json['last_used_at'] != null
          ? DateTime.parse(json['last_used_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$VpnProfileModelToJson(VpnProfileModel instance) => {
      'id': instance.id,
      'user_id': instance.userId,
      'name': instance.name,
      'server_id': instance.serverId,
      'protocol': instance.protocol,
      'config_data': instance.configData,
      'is_favorite': instance.isFavorite,
      'last_used_at': instance.lastUsedAt?.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
