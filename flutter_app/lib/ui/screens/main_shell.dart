import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_theme.dart';
import '../../services/vpn/vpn_service.dart';

class MainShell extends ConsumerStatefulWidget {
  final Widget child;

  const MainShell({required this.child, super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _currentIndex = 0;

  final List<String> _routes = [
    '/dashboard',
    '/servers',
    '/favorites',
    '/history',
    '/settings',
  ];

  void _onTabSelected(int index) {
    setState(() => _currentIndex = index);
    context.go(_routes[index]);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final vpnState = ref.watch(vpnServiceProvider);
    final isConnected = vpnState.status == VpnConnectionStatus.connected;

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: _onTabSelected,
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              elevation: 0,
              selectedItemColor: AppTheme.primaryLight,
              unselectedItemColor: isDark
                  ? AppTheme.textSecondaryDark
                  : AppTheme.textSecondaryLight,
              selectedLabelStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              items: [
                BottomNavigationBarItem(
                  icon: _buildNavIcon(Icons.dashboard_rounded, false),
                  activeIcon: _buildNavIcon(Icons.dashboard_rounded, true),
                  label: 'Dashboard',
                ),
                BottomNavigationBarItem(
                  icon: _buildNavIcon(Icons.public_rounded, false),
                  activeIcon: _buildNavIcon(Icons.public_rounded, true),
                  label: 'Servers',
                ),
                BottomNavigationBarItem(
                  icon: _buildConnectionIcon(isConnected, false),
                  activeIcon: _buildConnectionIcon(isConnected, true),
                  label: isConnected ? 'Connected' : 'Favorites',
                ),
                BottomNavigationBarItem(
                  icon: _buildNavIcon(Icons.history_rounded, false),
                  activeIcon: _buildNavIcon(Icons.history_rounded, true),
                  label: 'History',
                ),
                BottomNavigationBarItem(
                  icon: _buildNavIcon(Icons.settings_rounded, false),
                  activeIcon: _buildNavIcon(Icons.settings_rounded, true),
                  label: 'Settings',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavIcon(IconData icon, bool isSelected) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isSelected
            ? AppTheme.primaryLight.withOpacity(0.15)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, size: 22),
    );
  }

  Widget _buildConnectionIcon(bool isConnected, bool isSelected) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: isSelected
            ? LinearGradient(
                colors: [AppTheme.primaryLight, AppTheme.primaryDark],
              )
            : null,
        color: isSelected ? null : (isConnected ? AppTheme.success.withOpacity(0.15) : Colors.transparent),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        isConnected ? Icons.vpn_lock_rounded : Icons.favorite_border_rounded,
        size: 22,
        color: isSelected
            ? Colors.white
            : (isConnected ? AppTheme.success : null),
      ),
    );
  }
}
