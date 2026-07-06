import 'package:json_annotation/json_annotation.dart';

part 'connection_history_model.g.dart';

@JsonSerializable()
class ConnectionHistoryModel {
  final String id;
  final String userId;
  final String? serverId;
  final String? profileId;
  final DateTime connectedAt;
  final DateTime? disconnectedAt;
  final int? durationSeconds;
  final int bytesUploaded;
  final int bytesDownloaded;
  final int? avgPingMs;
  final String? disconnectReason;
  final String? clientIp;
  final String? clientCountry;
  final DateTime createdAt;

  ConnectionHistoryModel({
    required this.id,
    required this.userId,
    this.serverId,
    this.profileId,
    required this.connectedAt,
    this.disconnectedAt,
    this.durationSeconds,
    this.bytesUploaded = 0,
    this.bytesDownloaded = 0,
    this.avgPingMs,
    this.disconnectReason,
    this.clientIp,
    this.clientCountry,
    required this.createdAt,
  });

  factory ConnectionHistoryModel.fromJson(Map<String, dynamic> json) =>
      _$ConnectionHistoryModelFromJson(json);

  Map<String, dynamic> toJson() => _$ConnectionHistoryModelToJson(this);

  String get formattedDuration {
    if (durationSeconds == null) return 'N/A';
    final hours = durationSeconds! ~/ 3600;
    final minutes = (durationSeconds! % 3600) ~/ 60;
    final seconds = durationSeconds! % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }

  String get formattedDataUsage {
    final totalBytes = bytesUploaded + bytesDownloaded;
    if (totalBytes < 1024) {
      return '$totalBytes B';
    } else if (totalBytes < 1024 * 1024) {
      return '${(totalBytes / 1024).toStringAsFixed(1)} KB';
    } else if (totalBytes < 1024 * 1024 * 1024) {
      return '${(totalBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(totalBytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }
}
