import 'dart:async';
import 'package:flutter/services.dart';

/// Native platform channel for VPN tunnel management
/// Supports WireGuard and OpenVPN protocols via platform-specific implementations
class VpnNativeChannel {
  static const MethodChannel _channel = MethodChannel('com.monvpn.app/vpn');

  static VpnNativeChannel? _instance;
  factory VpnNativeChannel() => _instance ??= VpnNativeChannel._();
  VpnNativeChannel._();

  final StreamController<VpnNativeState> _stateController =
      StreamController<VpnNativeState>.broadcast();

  Stream<VpnNativeState> get stateStream => _stateController.stream;

  void init() {
    _channel.setMethodCallHandler(_handleMethodCall);
  }

  Future<dynamic> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onStateChange':
        final state = VpnNativeState.fromMap(call.arguments);
        _stateController.add(state);
        return null;
      case 'onError':
        _stateController.addError(call.arguments);
        return null;
      default:
        return null;
    }
  }

  /// Connect to VPN server using WireGuard protocol
  Future<bool> connectWireGuard({
    required String serverAddress,
    required int serverPort,
    required String privateKey,
    required String publicKey,
    required String dns,
    String? allowedApps,
  }) async {
    try {
      final result = await _channel.invokeMethod<bool>('connectWireGuard', {
        'serverAddress': serverAddress,
        'serverPort': serverPort,
        'privateKey': privateKey,
        'publicKey': publicKey,
        'dns': dns,
        'allowedApps': allowedApps,
      });
      return result ?? false;
    } on PlatformException catch (e) {
      throw VpnNativeException(e.message ?? 'Failed to connect', e.code);
    }
  }

  /// Connect to VPN server using OpenVPN protocol
  Future<bool> connectOpenVPN({
    required String config,
    required String username,
    required String password,
  }) async {
    try {
      final result = await _channel.invokeMethod<bool>('connectOpenVPN', {
        'config': config,
        'username': username,
        'password': password,
      });
      return result ?? false;
    } on PlatformException catch (e) {
      throw VpnNativeException(e.message ?? 'Failed to connect', e.code);
    }
  }

  /// Disconnect from VPN
  Future<bool> disconnect() async {
    try {
      final result = await _channel.invokeMethod<bool>('disconnect');
      return result ?? false;
    } on PlatformException catch (e) {
      throw VpnNativeException(e.message ?? 'Failed to disconnect', e.code);
    }
  }

  /// Get current VPN state
  Future<VpnNativeState?> getCurrentState() async {
    try {
      final result = await _channel.invokeMethod<Map>('getCurrentState');
      if (result == null) return null;
      return VpnNativeState.fromMap(Map<String, dynamic>.from(result));
    } on PlatformException {
      return null;
    }
  }

  /// Check if VPN is connected
  Future<bool> isConnected() async {
    try {
      final result = await _channel.invokeMethod<bool>('isConnected');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// Enable kill switch (blocks all traffic when VPN disconnects)
  Future<bool> enableKillSwitch(bool enabled) async {
    try {
      final result = await _channel.invokeMethod<bool>('enableKillSwitch', {
        'enabled': enabled,
      });
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// Check if device has VPN permission
  Future<bool> hasVpnPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('hasVpnPermission');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// Request VPN permission
  Future<bool> requestVpnPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('requestVpnPermission');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// Check if device is rooted/jailbroken
  Future<bool> isDeviceCompromised() async {
    try {
      final result = await _channel.invokeMethod<bool>('isDeviceCompromised');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// Dispose resources
  void dispose() {
    _stateController.close();
  }
}

/// VPN native state from platform channel
class VpnNativeState {
  final VpnNativeStatus status;
  final String? connectedServer;
  final int? connectionDuration;
  final int? bytesIn;
  final int? bytesOut;
  final String? error;

  const VpnNativeState({
    required this.status,
    this.connectedServer,
    this.connectionDuration,
    this.bytesIn,
    this.bytesOut,
    this.error,
  });

  factory VpnNativeState.fromMap(Map<String, dynamic> map) {
    return VpnNativeState(
      status: VpnNativeStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => VpnNativeStatus.disconnected,
      ),
      connectedServer: map['connectedServer'] as String?,
      connectionDuration: map['connectionDuration'] as int?,
      bytesIn: map['bytesIn'] as int?,
      bytesOut: map['bytesOut'] as int?,
      error: map['error'] as String?,
    );
  }
}

enum VpnNativeStatus {
  disconnected,
  connecting,
  connected,
  disconnecting,
  error,
}

/// Exception from native VPN implementation
class VpnNativeException implements Exception {
  final String message;
  final String? code;

  const VpnNativeException(this.message, [this.code]);

  @override
  String toString() => 'VpnNativeException: $message${code != null ? ' (code: $code)' : ''}';
}
