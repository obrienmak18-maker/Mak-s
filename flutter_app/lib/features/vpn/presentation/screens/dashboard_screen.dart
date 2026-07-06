import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../services/vpn/vpn_service.dart';
import '../../../../services/sync/sync_service.dart';
import '../../../servers/presentation/screens/server_list_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vpnState = ref.watch(vpnServiceProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(serversProvider);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                _buildHeader(isDark),
                const SizedBox(height: 24),
                _buildConnectionStatus(vpnState, isDark),
                const SizedBox(height: 24),
                _buildConnectButton(vpnState),
                const SizedBox(height: 24),
                _buildQuickActions(isDark, vpnState),
                const SizedBox(height: 32),
                _buildStatsSection(vpnState, isDark),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    final user = ref.watch(userProfileProvider);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MonVPN',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : AppTheme.textPrimaryLight,
                ),
              ).animate().fadeIn(),
              Text(
                'Secure. Fast. Reliable.',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
                ),
              ).animate().fadeIn(delay: 100.ms),
            ],
          ),
          Row(
            children: [
              _buildNotificationBadge(isDark),
              const SizedBox(width: 12),
              _buildAvatar(user, isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationBadge(bool isDark) {
    return GestureDetector(
      onTap: () => context.go('/notifications'),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(
          Icons.notifications_none_rounded,
          color: isDark ? Colors.white : AppTheme.textPrimaryLight,
          size: 22,
        ),
      ),
    ).animate().scale(delay: 200.ms);
  }

  Widget _buildAvatar(AsyncValue user, bool isDark) {
    return GestureDetector(
      onTap: () => context.go('/profile'),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.primaryLight, AppTheme.primaryDark],
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          Icons.person_outline_rounded,
          color: Colors.white,
          size: 24,
        ),
      ),
    ).animate().scale(delay: 300.ms);
  }

  Widget _buildConnectionStatus(VpnConnectionState vpnState, bool isDark) {
    bool isConnected = vpnState.status == VpnConnectionStatus.connected;
    bool isConnecting = vpnState.status == VpnConnectionStatus.connecting;
    bool isDisconnecting = vpnState.status == VpnConnectionStatus.disconnecting;

    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (isConnected) {
      statusColor = AppTheme.connected;
      statusText = 'Connected';
      statusIcon = Icons.shield_rounded;
    } else if (isConnecting || isDisconnecting) {
      statusColor = AppTheme.connecting;
      statusText = isConnecting ? 'Connecting...' : 'Disconnecting...';
      statusIcon = Icons.shield_rounded;
    } else {
      statusColor = AppTheme.disconnected;
      statusText = 'Disconnected';
      statusIcon = Icons.shield_outline_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: isConnected ? _pulseAnimation.value : 1.0,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        statusColor.withOpacity(0.2),
                        statusColor.withOpacity(0.1),
                      ],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: statusColor, width: 3),
                  ),
                  child: Icon(
                    statusIcon,
                    color: statusColor,
                    size: 40,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Text(
            statusText,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: statusColor,
            ),
          ).animate().fadeIn(),
          if (isConnected && vpnState.server != null) ...[
            const SizedBox(height: 8),
            Text(
              vpnState.server!.displayLocation,
              style: TextStyle(
                fontSize: 15,
                color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
              ),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildConnectButton(VpnConnectionState vpnState) {
    final bool isConnected = vpnState.status == VpnConnectionStatus.connected;
    final bool isConnecting = vpnState.status == VpnConnectionStatus.connecting;
    final bool isDisconnecting = vpnState.status == VpnConnectionStatus.disconnecting;
    final bool isProcessing = isConnecting || isDisconnecting;

    Color buttonColor = isConnected ? AppTheme.disconnected : AppTheme.connected;

    return GestureDetector(
      onTap: isProcessing
          ? null
          : () async {
              if (isConnected) {
                await ref.read(vpnServiceProvider.notifier).disconnect();
              } else {
                await ref.read(vpnServiceProvider.notifier).quickConnect();
              }
            },
      child: Container(
        width: double.infinity,
        height: 64,
        decoration: BoxDecoration(
          color: buttonColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: buttonColor.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isProcessing)
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            else ...[
              Icon(
                isConnected
                    ? Icons.power_settings_new_rounded
                    : Icons.power_settings_new_rounded,
                color: Colors.white,
                size: 28,
              ),
              const SizedBox(width: 12),
              Text(
                isConnecting
                    ? 'Connecting...'
                    : isDisconnecting
                        ? 'Disconnecting...'
                        : isConnected
                            ? 'Disconnect'
                            : 'Quick Connect',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildQuickActions(bool isDark, VpnConnectionState vpnState) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionCard(
            icon: Icons.public_rounded,
            title: 'Server',
            subtitle: vpnState.server?.name ?? 'Select Server',
            onTap: () => context.go('/servers'),
            isDark: isDark,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _QuickActionCard(
            icon: vpnState.server?.isPremium == true
                ? Icons.workspace_premium_rounded
                : Icons.speed_rounded,
            title: 'Speed',
            subtitle: vpnState.pingMs != null
                ? '${vpnState.pingMs} ms'
                : '-- ms',
            onTap: null,
            isDark: isDark,
          ),
        ),
      ],
    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildStatsSection(VpnConnectionState vpnState, bool isDark) {
    final bool isConnected = vpnState.status == VpnConnectionStatus.connected;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Statistics',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : AppTheme.textPrimaryLight,
                ),
              ),
              TextButton(
                onPressed: () => context.go('/stats'),
                child: Text(
                  'View All',
                  style: TextStyle(
                    color: AppTheme.primaryLight,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildStatItem(
                icon: Icons.timer_outlined,
                label: 'Duration',
                value: vpnState.formattedConnectionTime,
                isDark: isDark,
                isActive: isConnected,
              ),
              _buildStatItem(
                icon: Icons.upload_rounded,
                label: 'Upload',
                value: vpnState.formattedUpload,
                isDark: isDark,
                isActive: isConnected,
              ),
              _buildStatItem(
                icon: Icons.download_rounded,
                label: 'Download',
                value: vpnState.formattedDownload,
                isDark: isDark,
                isActive: isConnected,
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
    bool isActive = false,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isActive
                  ? AppTheme.primaryLight.withOpacity(0.1)
                  : (isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: isActive ? AppTheme.primaryLight : (isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight),
              size: 22,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isActive
                  ? AppTheme.primaryLight
                  : (isDark ? Colors.white : AppTheme.textPrimaryLight),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool isDark;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppTheme.primaryLight, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? AppTheme.textSecondaryDark
                          : AppTheme.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppTheme.textPrimaryLight,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.chevron_right_rounded,
                color: isDark
                    ? AppTheme.textSecondaryDark
                    : AppTheme.textSecondaryLight,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
