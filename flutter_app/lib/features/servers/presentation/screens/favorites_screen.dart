import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../models/vpn_server_model.dart';
import '../../../../services/sync/sync_service.dart';
import '../../../../services/vpn/vpn_service.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final favoritesAsync = ref.watch(favoriteServersProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Favorites',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : AppTheme.textPrimaryLight,
                ),
              ).animate().fadeIn(),
            ),
            Expanded(
              child: favoritesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, s) => Center(
                  child: Text('Error: $e',
                    style: TextStyle(color: AppTheme.error),
                  ),
                ),
                data: (servers) {
                  if (servers.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryLight.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.favorite_outline_rounded,
                              size: 48,
                              color: AppTheme.primaryLight,
                            ),
                          ).animate().scale(),
                          const SizedBox(height: 24),
                          Text(
                            'No Favorites Yet',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : AppTheme.textPrimaryLight,
                            ),
                          ).animate().fadeIn(delay: 200.ms),
                          const SizedBox(height: 8),
                          Text(
                            'Add servers to favorites for quick access',
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark
                                  ? AppTheme.textSecondaryDark
                                  : AppTheme.textSecondaryLight,
                            ),
                          ).animate().fadeIn(delay: 300.ms),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: 200,
                            height: 50,
                            child: ElevatedButton.icon(
                              onPressed: () => context.go('/servers'),
                              icon: const Icon(Icons.explore_rounded),
                              label: const Text('Browse Servers'),
                            ),
                          ).animate().fadeIn(delay: 400.ms),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: servers.length,
                    itemBuilder: (context, index) => _FavoriteServerCard(
                      server: servers[index],
                      isDark: isDark,
                    ).animate().fadeIn(delay: Duration(milliseconds: index * 50)),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteServerCard extends ConsumerWidget {
  final VpnServerModel server;
  final bool isDark;

  const _FavoriteServerCard({
    required this.server,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vpnState = ref.watch(vpnServiceProvider);
    final isSelected = vpnState.status == VpnConnectionStatus.connected &&
        vpnState.server?.id == server.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isSelected
            ? AppTheme.primaryLight.withOpacity(0.12)
            : (isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight),
        borderRadius: BorderRadius.circular(18),
        border: isSelected
            ? Border.all(color: AppTheme.primaryLight, width: 2)
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primaryLight, AppTheme.primaryDark],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                server.countryCode,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  server.city,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : AppTheme.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _buildInfoChip(
                      Icons.speed_rounded,
                      '${server.pingMs ?? '--'} ms',
                    ),
                    const SizedBox(width: 12),
                    _buildInfoChip(
                      Icons.people_outline_rounded,
                      '${server.load}%',
                    ),
                  ],
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: server.isAvailable ? AppTheme.success : AppTheme.warning,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                isSelected
                    ? Icons.power_settings_new_rounded
                    : Icons.play_circle_outline_rounded,
                color: isSelected
                    ? AppTheme.primaryLight
                    : (isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight),
                size: 32,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
          ),
        ),
      ],
    );
  }
}
