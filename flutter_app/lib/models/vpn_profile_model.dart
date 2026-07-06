import 'package:json_annotation/json_annotation.dart';

part 'vpn_profile_model.g.dart';

@JsonSerializable()
class VpnProfileModel {
  final String id;
  final String userId;
  final String name;
  final String? serverId;
  final String protocol;
  final Map<String, dynamic> configData;
  final bool isFavorite;
  final DateTime? lastUsedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  VpnProfileModel({
    required this.id,
    required this.userId,
    required this.name,
    this.serverId,
    this.protocol = 'wireguard',
    this.configData = const {},
    this.isFavorite = false,
    this.lastUsedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory VpnProfileModel.fromJson(Map<String, dynamic> json) =>
      _$VpnProfileModelFromJson(json);

  Map<String, dynamic> toJson() => _$VpnProfileModelToJson(this);

  VpnProfileModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? serverId,
    String? protocol,
    Map<String, dynamic>? configData,
    bool? isFavorite,
    DateTime? lastUsedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VpnProfileModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      serverId: serverId ?? this.serverId,
      protocol: protocol ?? this.protocol,
      configData: configData ?? this.configData,
      isFavorite: isFavorite ?? this.isFavorite,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
