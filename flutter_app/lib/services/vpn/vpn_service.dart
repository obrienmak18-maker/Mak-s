import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../models/vpn_server_model.dart';
import '../../models/connection_history_model.dart';

enum VpnConnectionStatus {
  disconnected,
  connecting,
  connected,
  disconnecting,
  error,
}

class VpnConnectionState {
  final VpnConnectionStatus status;
  final VpnServerModel? server;
  final String? connectedIp;
  final int connectionTimeSeconds;
  final int bytesUploaded;
  final int bytesDownloaded;
  final int? pingMs;
  final String? errorMessage;
  final DateTime? connectedAt;

  VpnConnectionState({
    this.status = VpnConnectionStatus.disconnected,
    this.server,
    this.connectedIp,
    this.connectionTimeSeconds = 0,
    this.bytesUploaded = 0,
    this.bytesDownloaded = 0,
    this.pingMs,
    this.errorMessage,
    this.connectedAt,
  });

  String get formattedConnectionTime {
    final hours = connectionTimeSeconds ~/ 3600;
    final minutes = (connectionTimeSeconds % 3600) ~/ 60;
    final seconds = connectionTimeSeconds % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get formattedUpload {
    if (bytesUploaded < 1024) return '$bytesUploaded B';
    if (bytesUploaded < 1024 * 1024) return '${(bytesUploaded / 1024).toStringAsFixed(1)} KB';
    if (bytesUploaded < 1024 * 1024 * 1024) {
      return '${(bytesUploaded / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytesUploaded / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  String get formattedDownload {
    if (bytesDownloaded < 1024) return '$bytesDownloaded B';
    if (bytesDownloaded < 1024 * 1024) {
      return '${(bytesDownloaded / 1024).toStringAsFixed(1)} KB';
    }
    if (bytesDownloaded < 1024 * 1024 * 1024) {
      return '${(bytesDownloaded / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytesDownloaded / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  VpnConnectionState copyWith({
    VpnConnectionStatus? status,
    VpnServerModel? server,
    String? connectedIp,
    int? connectionTimeSeconds,
    int? bytesUploaded,
    int? bytesDownloaded,
    int? pingMs,
    String? errorMessage,
    DateTime? connectedAt,
  }) {
    return VpnConnectionState(
      status: status ?? this.status,
      server: server ?? this.server,
      connectedIp: connectedIp ?? this.connectedIp,
      connectionTimeSeconds: connectionTimeSeconds ?? this.connectionTimeSeconds,
      bytesUploaded: bytesUploaded ?? this.bytesUploaded,
      bytesDownloaded: bytesDownloaded ?? this.bytesDownloaded,
      pingMs: pingMs ?? this.pingMs,
      errorMessage: errorMessage ?? this.errorMessage,
      connectedAt: connectedAt ?? this.connectedAt,
    );
  }
}

class VpnService extends StateNotifier<VpnConnectionState> {
  final SupabaseClient _supabase = Supabase.instance.client;
  Timer? _connectionTimer;
  Timer? _statsTimer;
  String? _currentConnectionId;

  VpnService() : super(VpnConnectionState());

  Future<void> connect(VpnServerModel server) async {
    try {
      state = VpnConnectionState(
        status: VpnConnectionStatus.connecting,
        server: server,
      );

      // Simulate VPN connection delay
      await Future.delayed(const Duration(seconds: 2));

      // Create connection history record
      _currentConnectionId = const Uuid().v4();
      await _supabase.from('connection_history').insert({
        'id': _currentConnectionId,
        'user_id': _supabase.auth.currentUser!.id,
        'server_id': server.id,
        'connected_at': DateTime.now().toIso8601String(),
        'bytes_uploaded': 0,
        'bytes_downloaded': 0,
      });

      state = VpnConnectionState(
        status: VpnConnectionStatus.connected,
        server: server,
        connectedIp: '10.0.0.${server.ipAddress.split('.').last}',
        pingMs: server.pingMs ?? 25,
        connectedAt: DateTime.now(),
      );

      _startConnectionTimer();
      _startStatsTimer();

      // Update user statistics
      await _updateUserStatistics(1);
    } catch (e) {
      state = VpnConnectionState(
        status: VpnConnectionStatus.error,
        server: server,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> disconnect() async {
    if (state.status != VpnConnectionStatus.connected) return;

    try {
      _connectionTimer?.cancel();
      _statsTimer?.cancel();

      final connectionDuration = state.connectedAt != null
          ? DateTime.now().difference(state.connectedAt!).inSeconds
          : 0;

      // Update connection history
      if (_currentConnectionId != null) {
        await _supabase.from('connection_history').update({
          'disconnected_at': DateTime.now().toIso8601String(),
          'duration_seconds': connectionDuration,
          'bytes_uploaded': state.bytesUploaded,
          'bytes_downloaded': state.bytesDownloaded,
          'avg_ping_ms': state.pingMs,
          'disconnect_reason': 'user_disconnect',
        }).eq('id', _currentConnectionId!);
      }

      // Update user statistics
      final stats = await _supabase
          .from('user_statistics')
          .select()
          .eq('user_id', _supabase.auth.currentUser!.id)
          .maybeSingle();

      if (stats != null) {
        await _supabase.from('user_statistics').update({
          'total_time_seconds': (stats['total_time_seconds'] ?? 0) + connectionDuration,
          'total_bytes_uploaded': (stats['total_bytes_uploaded'] ?? 0) + state.bytesUploaded,
          'total_bytes_downloaded': (stats['total_bytes_downloaded'] ?? 0) + state.bytesDownloaded,
          'longest_connection_seconds': connectionDuration > (stats['longest_connection_seconds'] ?? 0)
              ? connectionDuration
              : stats['longest_connection_seconds'],
          'updated_at': DateTime.now().toIso8601String(),
        }).eq('user_id', _supabase.auth.currentUser!.id);
      }

      state = VpnConnectionState(
        status: VpnConnectionStatus.disconnected,
      );

      // Update user statistics (decrement)
      await _updateUserStatistics(-1);
    } catch (e) {
      state = VpnConnectionState(
        status: VpnConnectionStatus.error,
        errorMessage: 'Failed to disconnect: $e',
      );
    }
  }

  Future<VpnServerModel?> getBestServer() async {
    try {
      final response = await _supabase
          .from('vpn_servers')
          .select()
          .eq('is_active', true)
          .eq('is_maintenance', false)
          .order('load', ascending: true)
          .order('ping_ms', ascending: true)
          .limit(1)
          .maybeSingle();

      if (response == null) return null;
      return VpnServerModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<void> quickConnect() async {
    final server = await getBestServer();
    if (server != null) {
      await connect(server);
    }
  }

  void _startConnectionTimer() {
    _connectionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.status == VpnConnectionStatus.connected) {
        state = state.copyWith(
          connectionTimeSeconds: state.connectionTimeSeconds + 1,
        );
      }
    });
  }

  void _startStatsTimer() {
    _statsTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (state.status == VpnConnectionStatus.connected) {
        // Simulate network activity
        final randomBytes = (DateTime.now().millisecondsSinceEpoch % 100000) + 10000;
        state = state.copyWith(
          bytesUploaded: state.bytesUploaded + (randomBytes ~/ 2),
          bytesDownloaded: state.bytesDownloaded + randomBytes,
          pingMs: (state.pingMs ?? 25) + (DateTime.now().millisecond % 5) - 2,
        );
      }
    });
  }

  Future<void> _updateUserStatistics(int connectionDelta) async {
    try {
      await _supabase.rpc('update_connection_count', params: {
        'user_id': _supabase.auth.currentUser!.id,
        'delta': connectionDelta,
      });
    } catch (e) {
      // Function might not exist, ignore
    }
  }
}

final vpnServiceProvider =
    StateNotifierProvider<VpnService, VpnConnectionState>((ref) {
  return VpnService();
});

final vpnStatusProvider = Provider<VpnConnectionStatus>((ref) {
  return ref.watch(vpnServiceProvider).status;
});
