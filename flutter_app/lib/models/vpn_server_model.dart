import 'package:json_annotation/json_annotation.dart';

part 'vpn_server_model.g.dart';

@JsonSerializable()
class VpnServerModel {
  final String id;
  final String name;
  final String hostname;
  final String ipAddress;
  final int port;
  final String country;
  final String city;
  final String countryCode;
  final double? latitude;
  final double? longitude;
  final String serverType;
  final String protocol;
  final int load;
  final int maxUsers;
  final int currentUsers;
  final int? pingMs;
  final bool isActive;
  final bool isPremium;
  final bool isMaintenance;
  final String? publicKey;
  final List<String> features;
  final DateTime createdAt;
  final DateTime updatedAt;

  VpnServerModel({
    required this.id,
    required this.name,
    required this.hostname,
    required this.ipAddress,
    this.port = 51820,
    required this.country,
    required this.city,
    this.countryCode = 'US',
    this.latitude,
    this.longitude,
    this.serverType = 'wireguard',
    this.protocol = 'udp',
    this.load = 0,
    this.maxUsers = 1000,
    this.currentUsers = 0,
    this.pingMs,
    this.isActive = true,
    this.isPremium = false,
    this.isMaintenance = false,
    this.publicKey,
    this.features = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory VpnServerModel.fromJson(Map<String, dynamic> json) =>
      _$VpnServerModelFromJson(json);

  Map<String, dynamic> toJson() => _$VpnServerModelToJson(this);

  String get loadPercentage => '${load}%';

  bool get isAvailable => isActive && !isMaintenance && currentUsers < maxUsers;

  String get displayLocation => '$city, $country';

  VpnServerModel copyWith({
    String? id,
    String? name,
    String? hostname,
    String? ipAddress,
    int? port,
    String? country,
    String? city,
    String? countryCode,
    double? latitude,
    double? longitude,
    String? serverType,
    String? protocol,
    int? load,
    int? maxUsers,
    int? currentUsers,
    int? pingMs,
    bool? isActive,
    bool? isPremium,
    bool? isMaintenance,
    String? publicKey,
    List<String>? features,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VpnServerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      hostname: hostname ?? this.hostname,
      ipAddress: ipAddress ?? this.ipAddress,
      port: port ?? this.port,
      country: country ?? this.country,
      city: city ?? this.city,
      countryCode: countryCode ?? this.countryCode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      serverType: serverType ?? this.serverType,
      protocol: protocol ?? this.protocol,
      load: load ?? this.load,
      maxUsers: maxUsers ?? this.maxUsers,
      currentUsers: currentUsers ?? this.currentUsers,
      pingMs: pingMs ?? this.pingMs,
      isActive: isActive ?? this.isActive,
      isPremium: isPremium ?? this.isPremium,
      isMaintenance: isMaintenance ?? this.isMaintenance,
      publicKey: publicKey ?? this.publicKey,
      features: features ?? this.features,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
