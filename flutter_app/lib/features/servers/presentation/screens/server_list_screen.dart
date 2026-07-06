import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../models/vpn_server_model.dart';
import '../../../../services/sync/sync_service.dart';
import '../../../../services/vpn/vpn_service.dart';

class ServerListScreen extends ConsumerStatefulWidget {
  const ServerListScreen({super.key});

  @override
  ConsumerState<ServerListScreen> createState() => _ServerListScreenState();
}

class _ServerListScreenState extends ConsumerState<ServerListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(isDark),
            const SizedBox(height: 16),
            _buildSearchBar(isDark),
            const SizedBox(height: 16),
            _buildTabBar(isDark),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _AllServersTab(
                    searchQuery: _searchQuery,
                    isDark: isDark,
                  ),
                  _FavoritesTab(
                    searchQuery: _searchQuery,
                    isDark: isDark,
                  ),
                  _RecommendedTab(
                    searchQuery: _searchQuery,
                    isDark: isDark,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Select Server',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppTheme.textPrimaryLight,
            ),
          ).animate().fadeIn(),
          GestureDetector(
            onTap: () => context.go('/settings'),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.tune_rounded,
                color: isDark ? Colors.white : AppTheme.textPrimaryLight,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value.toLowerCase();
          });
        },
        decoration: InputDecoration(
          hintText: 'Search servers...',
          prefixIcon: Icon(
            Icons.search_rounded,
            color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.clear_rounded,
                    color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                )
              : null,
        ),
      ),
    ).animate().fadeIn(delay: 100.ms);
  }

  Widget _buildTabBar(bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppTheme.primaryLight,
          borderRadius: BorderRadius.circular(12),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorPadding: const EdgeInsets.all(4),
        labelColor: Colors.white,
        unselectedLabelColor: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        tabs: const [
          Tab(text: 'All'),
          Tab(text: 'Favorites'),
          Tab(text: 'Fastest'),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }
}

class _AllServersTab extends ConsumerWidget {
  final String searchQuery;
  final bool isDark;

  const _AllServersTab({
    required this.searchQuery,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serversAsync = ref.watch(serversProvider);

    return serversAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (error, stack) => Center(
        child: Text(
          'Error loading servers',
          style: TextStyle(color: isDark ? Colors.white : AppTheme.textPrimaryLight),
        ),
      ),
      data: (servers) {
        final filteredServers = searchQuery.isEmpty
            ? servers
            : servers
                .where((s) =>
                    s.name.toLowerCase().contains(searchQuery) ||
                    s.country.toLowerCase().contains(searchQuery) ||
                    s.city.toLowerCase().contains(searchQuery))
                .toList();

        // Group servers by country
        final groupedServers = <String, List<VpnServerModel>>{};
        for (final server in filteredServers) {
          groupedServers.putIfAbsent(server.country, () => []).add(server);
        }
        final sortedCountries = groupedServers.keys.toList()..sort();

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          itemCount: sortedCountries.length,
          itemBuilder: (context, index) {
            final country = sortedCountries[index];
            final countryServers = groupedServers[country]!;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    country,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
                    ),
                  ),
                ).animate().fadeIn(delay: Duration(milliseconds: index * 50)),
                ...countryServers.map((server) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ServerCard(
                        server: server,
                        isDark: isDark,
                      ),
                    )),
              ],
            ).animate().fadeIn();
          },
        );
      },
    );
  }
}

class _FavoritesTab extends ConsumerWidget {
  final String searchQuery;
  final bool isDark;

  const _FavoritesTab({
    required this.searchQuery,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoriteServersProvider);

    return favoritesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Text(
          'Error loading favorites',
          style: TextStyle(color: isDark ? Colors.white : AppTheme.textPrimaryLight),
        ),
      ),
      data: (servers) {
        if (servers.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.favorite_outline_rounded,
                  size: 64,
                  color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
                ),
                const SizedBox(height: 16),
                Text(
                  'No favorites yet',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : AppTheme.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Add servers to favorites for quick access',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: servers.length,
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ServerCard(
              server: servers[index],
              isDark: isDark,
              showFavorite: true,
            ),
          ).animate().fadeIn(delay: Duration(milliseconds: index * 50)),
        );
      },
    );
  }
}

class _RecommendedTab extends ConsumerWidget {
  final String searchQuery;
  final bool isDark;

  const _RecommendedTab({
    required this.searchQuery,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serversAsync = ref.watch(serversProvider);

    return serversAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Text(
          'Error',
          style: TextStyle(color: isDark ? Colors.white : AppTheme.textPrimaryLight),
        ),
      ),
      data: (servers) {
        // Sort by ping then load
        final recommended = List<VpnServerModel>.from(servers)
          ..sort((a, b) {
            final pingCompare = (a.pingMs ?? 999).compareTo(b.pingMs ?? 999);
            if (pingCompare != 0) return pingCompare;
            return a.load.compareTo(b.load);
          });

        final topServers = recommended.take(10);

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: topServers.length,
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ServerCard(
              server: topServers.elementAt(index),
              isDark: isDark,
              rank: index + 1,
            ),
          ).animate().fadeIn(delay: Duration(milliseconds: index * 50)),
        );
      },
    );
  }
}

class _ServerCard extends ConsumerStatefulWidget {
  final VpnServerModel server;
  final bool isDark;
  final bool showFavorite;
  final int? rank;

  const _ServerCard({
    required this.server,
    required this.isDark,
    this.showFavorite = false,
    this.rank,
  });

  @override
  ConsumerState<_ServerCard> createState() => _ServerCardState();
}

class _ServerCardState extends ConsumerState<_ServerCard> {
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkFavorite();
  }

  Future<void> _checkFavorite() async {
    final isFav = await ref.read(syncServiceProvider).isServerFavorite(widget.server.id);
    if (mounted) {
      setState(() => _isFavorite = isFav);
    }
  }

  Future<void> _toggleFavorite() async {
    final syncService = ref.read(syncServiceProvider);
    if (_isFavorite) {
      await syncService.removeFavoriteServer(widget.server.id);
      ref.invalidate(favoriteServersProvider);
    } else {
      await syncService.addFavoriteServer(widget.server.id);
      ref.invalidate(favoriteServersProvider);
    }
    setState(() => _isFavorite = !_isFavorite);
  }

  Future<void> _connectToServer() async {
    await ref.read(vpnServiceProvider.notifier).connect(widget.server);
    if (mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vpnState = ref.watch(vpnServiceProvider);
    final bool isConnected = vpnState.status == VpnConnectionStatus.connected;
    final bool isSelected = isConnected && vpnState.server?.id == widget.server.id;

    Color statusColor = AppTheme.success;
    IconData statusIcon = Icons.signal_cellular_4_bar_rounded;
    if (widget.server.isMaintenance) {
      statusColor = AppTheme.warning;
      statusIcon = Icons.build_rounded;
    } else if (widget.server.load > 80) {
      statusColor = AppTheme.error;
      statusIcon = Icons.signal_cellular_alt_rounded;
    }

    return GestureDetector(
      onTap: _connectToServer,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryLight.withOpacity(0.15)
              : (widget.isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight),
          borderRadius: BorderRadius.circular(18),
          border: isSelected
              ? Border.all(color: AppTheme.primaryLight, width: 2)
              : null,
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
            if (widget.rank != null) ...[
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: widget.rank! <= 3
                      ? AppTheme.primaryLight.withOpacity(0.15)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    '${widget.rank}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: widget.rank! <= 3
                          ? AppTheme.primaryLight
                          : (widget.isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: widget.isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.black.withOpacity(0.03),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  widget.server.countryCode,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: widget.isDark ? Colors.white : AppTheme.textPrimaryLight,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        widget.server.city,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: widget.isDark ? Colors.white : AppTheme.textPrimaryLight,
                        ),
                      ),
                      if (widget.server.isPremium) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.warning.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Icon(
                            Icons.workspace_premium_rounded,
                            size: 14,
                            color: AppTheme.warning,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        statusIcon,
                        size: 14,
                        color: statusColor.withOpacity(0.8),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.server.pingMs ?? '--'} ms',
                        style: TextStyle(
                          fontSize: 13,
                          color: widget.isDark
                              ? AppTheme.textSecondaryDark
                              : AppTheme.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: _toggleFavorite,
              child: Container(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  _isFavorite ? Icons.favorite : Icons.favorite_border_rounded,
                  color: _isFavorite ? AppTheme.error : (widget.isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight),
                  size: 22,
                ),
              ),
            ),
            Icon(
              isSelected
                  ? Icons.check_circle
                  : Icons.chevron_right_rounded,
              color: isSelected
                  ? AppTheme.primaryLight
                  : (widget.isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}
