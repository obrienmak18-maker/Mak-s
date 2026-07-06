// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vpn_server_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VpnServerModel _$VpnServerModelFromJson(Map<String, dynamic> json) =>
    VpnServerModel(
      id: json['id'] as String,
      name: json['name'] as String,
      hostname: json['hostname'] as String,
      ipAddress: json['ip_address'] as String,
      port: json['port'] as int? ?? 51820,
      country: json['country'] as String,
      city: json['city'] as String,
      countryCode: json['country_code'] as String? ?? 'US',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      serverType: json['server_type'] as String? ?? 'wireguard',
      protocol: json['protocol'] as String? ?? 'udp',
      load: json['load'] as int? ?? 0,
      maxUsers: json['max_users'] as int? ?? 1000,
      currentUsers: json['current_users'] as int? ?? 0,
      pingMs: json['ping_ms'] as int?,
      isActive: json['is_active'] as bool? ?? true,
      isPremium: json['is_premium'] as bool? ?? false,
      isMaintenance: json['is_maintenance'] as bool? ?? false,
      publicKey: json['public_key'] as String?,
      features: (json['features'] as List<dynamic>?)?.cast<String>() ?? [],
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$VpnServerModelToJson(VpnServerModel instance) => {
      'id': instance.id,
      'name': instance.name,
      'hostname': instance.hostname,
      'ip_address': instance.ipAddress,
      'port': instance.port,
      'country': instance.country,
      'city': instance.city,
      'country_code': instance.countryCode,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'server_type': instance.serverType,
      'protocol': instance.protocol,
      'load': instance.load,
      'max_users': instance.maxUsers,
      'current_users': instance.currentUsers,
      'ping_ms': instance.pingMs,
      'is_active': instance.isActive,
      'is_premium': instance.isPremium,
      'is_maintenance': instance.isMaintenance,
      'public_key': instance.publicKey,
      'features': instance.features,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
