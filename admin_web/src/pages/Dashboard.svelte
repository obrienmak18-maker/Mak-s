<script>
  import { onMount } from 'svelte';
  import { supabase } from '../lib/supabase';

  let stats = {
    totalUsers: 0,
    activeConnections: 0,
    totalServers: 0,
    activeServers: 0,
    premiumUsers: 0,
  };

  let recentConnections = [];
  let topServers = [];

  onMount(async () => {
    await loadStats();
    await loadRecentConnections();
    await loadTopServers();
  });

  async function loadStats() {
    const { count: totalUsers } = await supabase.from('users').select('*', { count: 'exact', head: true });
    const { data: servers } = await supabase.from('vpn_servers').select('*');
    const { count: premiumUsers } = await supabase.from('users').select('*', { count: 'exact', head: true }).eq('subscription_tier', 'premium');

    stats = {
      totalUsers: totalUsers || 0,
      activeConnections: 0,
      totalServers: servers?.length || 0,
      activeServers: servers?.filter(s => s.is_active).length || 0,
      premiumUsers: premiumUsers || 0,
    };
  }

  async function loadRecentConnections() {
    const { data } = await supabase
      .from('connection_history')
      .select(`
        *,
        users (email),
        vpn_servers (name, country)
      `)
      .order('connected_at', { ascending: false })
      .limit(10);

    recentConnections = data || [];
  }

  async function loadTopServers() {
    const { data } = await supabase
      .from('vpn_servers')
      .select('*')
      .order('current_users', { ascending: false })
      .limit(5);

    topServers = data || [];
  }

  function formatBytes(bytes) {
    if (!bytes) return '0 B';
    const k = 1024;
    const sizes = ['B', 'KB', 'MB', 'GB', 'TB'];
    const i = Math.floor(Math.log(bytes) / Math.log(k));
    return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
  }
</script>

<div class="dashboard">
  <header class="page-header">
    <h1>Dashboard</h1>
    <p>Welcome to MonVPN Admin Panel</p>
  </header>

  <div class="stats-grid">
    <div class="stat-card">
      <div class="stat-icon users">
        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/>
          <circle cx="9" cy="7" r="4"/>
          <path d="M23 21v-2a4 4 0 0 0-3-3.87"/>
          <path d="M16 3.13a4 4 0 0 1 0 7.75"/>
        </svg>
      </div>
      <div class="stat-content">
        <span class="stat-value">{stats.totalUsers}</span>
        <span class="stat-label">Total Users</span>
      </div>
    </div>

    <div class="stat-card">
      <div class="stat-icon servers">
        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <rect x="2" y="2" width="20" height="8" rx="2"/>
          <rect x="2" y="14" width="20" height="8" rx="2"/>
        </svg>
      </div>
      <div class="stat-content">
        <span class="stat-value">{stats.activeServers}/{stats.totalServers}</span>
        <span class="stat-label">Active Servers</span>
      </div>
    </div>

    <div class="stat-card">
      <div class="stat-icon premium">
        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z"/>
        </svg>
      </div>
      <div class="stat-content">
        <span class="stat-value">{stats.premiumUsers}</span>
        <span class="stat-label">Premium Users</span>
      </div>
    </div>

    <div class="stat-card">
      <div class="stat-icon connections">
        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M22 12h-4l-3 9L9 3l-3 9H2"/>
        </svg>
      </div>
      <div class="stat-content">
        <span class="stat-value">{stats.activeConnections}</span>
        <span class="stat-label">Active Connections</span>
      </div>
    </div>
  </div>

  <div class="content-grid">
    <div class="card">
      <div class="card-header">
        <h2>Top Servers</h2>
      </div>
      <div class="card-body">
        {#each topServers as server}
          <div class="server-row">
            <div class="server-info">
              <span class="server-flag">{server.country_code}</span>
              <div>
                <span class="server-name">{server.name}</span>
                <span class="server-location">{server.city}, {server.country}</span>
              </div>
            </div>
            <div class="server-stats">
              <span class="user-count">{server.current_users}</span>
              <span class="load-badge" style:background-color={server.load > 80 ? 'var(--error)' : server.load > 50 ? 'var(--warning)' : 'var(--success)'}>{server.load}%</span>
            </div>
          </div>
        {/each}
      </div>
    </div>

    <div class="card">
      <div class="card-header">
        <h2>Recent Connections</h2>
      </div>
      <div class="card-body">
        {#each recentConnections as conn}
          <div class="connection-row">
            <div class="connection-info">
              <span class="connection-email">{conn.users?.email || 'Unknown'}</span>
              <span class="connection-server">{conn.vpn_servers?.name || 'Unknown Server'}</span>
            </div>
            <div class="connection-meta">
              <span class="connection-time">{new Date(conn.connected_at).toLocaleTimeString()}</span>
              <span class="connection-date">{new Date(conn.connected_at).toLocaleDateString()}</span>
            </div>
          </div>
        {/each}
      </div>
    </div>
  </div>
</div>

<style>
  .dashboard {
    padding: 32px;
  }

  .page-header {
    margin-bottom: 32px;
  }

  .page-header h1 {
    font-size: 28px;
    font-weight: 700;
  }

  .page-header p {
    color: var(--text-secondary);
    margin-top: 8px;
  }

  .stats-grid {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 20px;
    margin-bottom: 32px;
  }

  @media (max-width: 1200px) {
    .stats-grid {
      grid-template-columns: repeat(2, 1fr);
    }
  }

  @media (max-width: 600px) {
    .stats-grid {
      grid-template-columns: 1fr;
    }
  }

  .stat-card {
    background: var(--surface);
    border-radius: 16px;
    padding: 24px;
    display: flex;
    align-items: center;
    gap: 16px;
  }

  .stat-icon {
    width: 56px;
    height: 56px;
    border-radius: 14px;
    display: flex;
    align-items: center;
    justify-content: center;
  }

  .stat-icon.users {
    background: rgba(0, 212, 170, 0.15);
    color: var(--primary);
  }

  .stat-icon.servers {
    background: rgba(66, 153, 225, 0.15);
    color: var(--info);
  }

  .stat-icon.premium {
    background: rgba(236, 201, 75, 0.15);
    color: var(--warning);
  }

  .stat-icon.connections {
    background: rgba(72, 187, 120, 0.15);
    color: var(--success);
  }

  .stat-content {
    display: flex;
    flex-direction: column;
  }

  .stat-value {
    font-size: 28px;
    font-weight: 700;
  }

  .stat-label {
    font-size: 13px;
    color: var(--text-secondary);
    margin-top: 4px;
  }

  .content-grid {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 20px;
  }

  @media (max-width: 900px) {
    .content-grid {
      grid-template-columns: 1fr;
    }
  }

  .card {
    background: var(--surface);
    border-radius: 16px;
    overflow: hidden;
  }

  .card-header {
    padding: 20px 24px;
    border-bottom: 1px solid var(--border);
  }

  .card-header h2 {
    font-size: 16px;
    font-weight: 600;
  }

  .card-body {
    padding: 16px;
  }

  .server-row, .connection-row {
    padding: 12px;
    border-radius: 12px;
    transition: background 0.2s;
  }

  .server-row:hover, .connection-row:hover {
    background: rgba(255, 255, 255, 0.03);
  }

  .server-info {
    display: flex;
    align-items: center;
    gap: 12px;
  }

  .server-flag {
    font-size: 20px;
  }

  .server-name {
    font-weight: 600;
    display: block;
  }

  .server-location {
    font-size: 13px;
    color: var(--text-secondary);
  }

  .server-row {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 8px;
  }

  .server-stats {
    display: flex;
    align-items: center;
    gap: 12px;
  }

  .user-count {
    font-weight: 600;
  }

  .load-badge {
    padding: 4px 10px;
    border-radius: 6px;
    font-size: 12px;
    font-weight: 600;
    color: white;
  }

  .connection-row {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 8px;
  }

  .connection-email {
    font-weight: 500;
    display: block;
  }

  .connection-server {
    font-size: 13px;
    color: var(--text-secondary);
  }

  .connection-meta {
    text-align: right;
  }

  .connection-time {
    display: block;
    font-weight: 500;
  }

  .connection-date {
    font-size: 12px;
    color: var(--text-secondary);
  }
</style>
