<script>
  import { onMount } from 'svelte';
  import { supabase } from '../lib/supabase';

  let servers = [];
  let showModal = false;
  let editingServer = null;
  let searchQuery = '';

  let formData = {
    name: '',
    hostname: '',
    ip_address: '',
    port: 51820,
    country: '',
    city: '',
    country_code: '',
    server_type: 'wireguard',
    protocol: 'udp',
    is_active: true,
    is_premium: false,
    is_maintenance: false,
  };

  onMount(async () => {
    await loadServers();
  });

  async function loadServers() {
    const { data } = await supabase
      .from('vpn_servers')
      .select('*')
      .order('created_at', { ascending: false });
    servers = data || [];
  }

  function openAddModal() {
    editingServer = null;
    formData = {
      name: '',
      hostname: '',
      ip_address: '',
      port: 51820,
      country: '',
      city: '',
      country_code: '',
      server_type: 'wireguard',
      protocol: 'udp',
      is_active: true,
      is_premium: false,
      is_maintenance: false,
    };
    showModal = true;
  }

  function openEditModal(server) {
    editingServer = server;
    formData = { ...server };
    showModal = true;
  }

  async function saveServer() {
    if (editingServer) {
      await supabase.from('vpn_servers').update(formData).eq('id', editingServer.id);
    } else {
      await supabase.from('vpn_servers').insert(formData);
    }
    showModal = false;
    await loadServers();
  }

  async function toggleServerStatus(server) {
    await supabase
      .from('vpn_servers')
      .update({ is_active: !server.is_active })
      .eq('id', server.id);
    await loadServers();
  }

  async function toggleMaintenance(server) {
    await supabase
      .from('vpn_servers')
      .update({ is_maintenance: !server.is_maintenance })
      .eq('id', server.id);
    await loadServers();
  }

  async function deleteServer(id) {
    if (confirm('Are you sure you want to delete this server?')) {
      await supabase.from('vpn_servers').delete().eq('id', id);
      await loadServers();
    }
  }

  $: filteredServers = servers.filter(s =>
    s.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
    s.country.toLowerCase().includes(searchQuery.toLowerCase()) ||
    s.city.toLowerCase().includes(searchQuery.toLowerCase())
  );
</script>

<div class="servers-page">
  <header class="page-header">
    <div>
      <h1>VPN Servers</h1>
      <p>Manage your VPN server infrastructure</p>
    </div>
    <div class="header-actions">
      <div class="search-box">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <circle cx="11" cy="11" r="8"/>
          <line x1="21" y1="21" x2="16.65" y2="16.65"/>
        </svg>
        <input type="text" placeholder="Search servers..." bind:value={searchQuery} />
      </div>
      <button class="add-btn" on:click={openAddModal}>
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <line x1="12" y1="5" x2="12" y2="19"/>
          <line x1="5" y1="12" x2="19" y2="12"/>
        </svg>
        Add Server
      </button>
    </div>
  </header>

  <div class="servers-grid">
    {#each filteredServers as server}
      <div class="server-card" class:inactive={!server.is_active} class:maintenance={server.is_maintenance}>
        <div class="server-header">
          <div class="server-flag">{server.country_code}</div>
          <div class="server-status">
            {#if server.is_maintenance}
              <span class="status-badge maintenance">Maintenance</span>
            {:else if server.is_active}
              <span class="status-badge active">Active</span>
            {:else}
              <span class="status-badge inactive">Inactive</span>
            {/if}
            {#if server.is_premium}
              <span class="status-badge premium">Premium</span>
            {/if}
          </div>
        </div>

        <div class="server-details">
          <h3>{server.name}</h3>
          <p class="location">{server.city}, {server.country}</p>
          <p class="hostname">{server.hostname}</p>
        </div>

        <div class="server-metrics">
          <div class="metric">
            <span class="metric-value">{server.current_users}</span>
            <span class="metric-label">Users</span>
          </div>
          <div class="metric">
            <span class="metric-value" style:color={server.load > 80 ? 'var(--error)' : server.load > 50 ? 'var(--warning)' : 'var(--success)'}>{server.load}%</span>
            <span class="metric-label">Load</span>
          </div>
          <div class="metric">
            <span class="metric-value">{server.ping_ms || '--'}ms</span>
            <span class="metric-label">Ping</span>
          </div>
        </div>

        <div class="server-actions">
          <button class="action-btn" on:click={() => toggleServerStatus(server)} title={server.is_active ? 'Deactivate' : 'Activate'}>
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M18.36 6.64a9 9 0 1 1-12.73 0"/>
              <line x1="12" y1="2" x2="12" y2="12"/>
            </svg>
          </button>
          <button class="action-btn" on:click={() => toggleMaintenance(server)} title="Toggle Maintenance">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.77-3.77a6 6 0 0 1-7.94 7.94l-6.91 6.91a2.12 2.12 0 0 1-3-3l6.91-6.91a6 6 0 0 1 7.94-7.94l-3.76 3.76z"/>
            </svg>
          </button>
          <button class="action-btn" on:click={() => openEditModal(server)} title="Edit">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/>
              <path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/>
            </svg>
          </button>
          <button class="action-btn delete" on:click={() => deleteServer(server.id)} title="Delete">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
              <polyline points="3 6 5 6 21 6"/>
              <path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"/>
            </svg>
          </button>
        </div>
      </div>
    {:else}
      <div class="empty-state">
        <svg width="64" height="64" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
          <rect x="2" y="2" width="20" height="8" rx="2"/>
          <rect x="2" y="14" width="20" height="8" rx="2"/>
        </svg>
        <h3>No Servers Found</h3>
        <p>Add your first server to get started</p>
        <button class="add-btn" on:click={openAddModal}>Add Server</button>
      </div>
    {/each}
  </div>
</div>

{#if showModal}
  <div class="modal-overlay" on:click={() => showModal = false}>
    <div class="modal" on:click|stopPropagation>
      <div class="modal-header">
        <h2>{editingServer ? 'Edit Server' : 'Add New Server'}</h2>
        <button class="close-btn" on:click={() => showModal = false}>&times;</button>
      </div>
      <form on:submit|preventDefault={saveServer}>
        <div class="modal-body">
          <div class="form-row">
            <div class="form-group">
              <label>Name</label>
              <input type="text" bind:value={formData.name} required />
            </div>
            <div class="form-group">
              <label>Hostname</label>
              <input type="text" bind:value={formData.hostname} required />
            </div>
          </div>
          <div class="form-row">
            <div class="form-group">
              <label>IP Address</label>
              <input type="text" bind:value={formData.ip_address} required />
            </div>
            <div class="form-group">
              <label>Port</label>
              <input type="number" bind:value={formData.port} required />
            </div>
          </div>
          <div class="form-row">
            <div class="form-group">
              <label>Country</label>
              <input type="text" bind:value={formData.country} required />
            </div>
            <div class="form-group">
              <label>City</label>
              <input type="text" bind:value={formData.city} required />
            </div>
          </div>
          <div class="form-row">
            <div class="form-group">
              <label>Country Code</label>
              <input type="text" bind:value={formData.country_code} maxlength="2" required />
            </div>
            <div class="form-group">
              <label>Server Type</label>
              <select bind:value={formData.server_type}>
                <option value="wireguard">WireGuard</option>
                <option value="openvpn">OpenVPN</option>
              </select>
            </div>
          </div>
          <div class="form-row checkboxes">
            <label class="checkbox-label">
              <input type="checkbox" bind:checked={formData.is_active} />
              Active
            </label>
            <label class="checkbox-label">
              <input type="checkbox" bind:checked={formData.is_premium} />
              Premium
            </label>
            <label class="checkbox-label">
              <input type="checkbox" bind:checked={formData.is_maintenance} />
              Maintenance Mode
            </label>
          </div>
        </div>
        <div class="modal-footer">
          <button type="button" class="cancel-btn" on:click={() => showModal = false}>Cancel</button>
          <button type="submit" class="save-btn">{editingServer ? 'Save Changes' : 'Add Server'}</button>
        </div>
      </form>
    </div>
  </div>
{/if}

<style>
  .servers-page {
    padding: 32px;
  }

  .page-header {
    display: flex;
    justify-content: space-between;
    align-items: flex-start;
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

  .header-actions {
    display: flex;
    gap: 16px;
  }

  .search-box {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 12px 16px;
    background: var(--surface);
    border-radius: 12px;
    border: 1px solid var(--border);
  }

  .search-box input {
    background: transparent;
    border: none;
    color: var(--text-primary);
    font-size: 14px;
    width: 200px;
  }

  .add-btn {
    display: flex;
    align-items: center;
    gap: 8px;
    padding: 12px 20px;
    background: linear-gradient(135deg, var(--primary), var(--primary-dark));
    border-radius: 12px;
    font-size: 14px;
    font-weight: 600;
    color: #000;
  }

  .servers-grid {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
    gap: 20px;
  }

  .server-card {
    background: var(--surface);
    border-radius: 16px;
    padding: 20px;
    transition: transform 0.2s, box-shadow 0.2s;
  }

  .server-card:hover {
    transform: translateY(-4px);
    box-shadow: 0 12px 24px rgba(0, 0, 0, 0.2);
  }

  .server-card.inactive {
    opacity: 0.6;
  }

  .server-card.maintenance {
    border: 1px solid var(--warning);
  }

  .server-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 16px;
  }

  .server-flag {
    font-size: 32px;
  }

  .server-status {
    display: flex;
    gap: 8px;
  }

  .status-badge {
    padding: 4px 10px;
    border-radius: 6px;
    font-size: 11px;
    font-weight: 600;
    text-transform: uppercase;
  }

  .status-badge.active {
    background: rgba(72, 187, 120, 0.15);
    color: var(--success);
  }

  .status-badge.inactive {
    background: rgba(160, 174, 192, 0.15);
    color: var(--text-secondary);
  }

  .status-badge.maintenance {
    background: rgba(236, 201, 75, 0.15);
    color: var(--warning);
  }

  .status-badge.premium {
    background: rgba(236, 201, 75, 0.15);
    color: var(--warning);
  }

  .server-details h3 {
    font-size: 18px;
    font-weight: 600;
    margin-bottom: 4px;
  }

  .location {
    font-size: 14px;
    color: var(--text-secondary);
  }

  .hostname {
    font-size: 12px;
    color: var(--text-secondary);
    font-family: monospace;
    margin-top: 4px;
  }

  .server-metrics {
    display: flex;
    justify-content: space-between;
    margin: 16px 0;
    padding: 12px;
    background: rgba(255, 255, 255, 0.03);
    border-radius: 12px;
  }

  .metric {
    text-align: center;
  }

  .metric-value {
    display: block;
    font-size: 16px;
    font-weight: 700;
  }

  .metric-label {
    font-size: 11px;
    color: var(--text-secondary);
  }

  .server-actions {
    display: flex;
    gap: 8px;
    justify-content: flex-end;
    padding-top: 16px;
    border-top: 1px solid var(--border);
  }

  .action-btn {
    padding: 10px;
    border-radius: 10px;
    background: rgba(255, 255, 255, 0.05);
    color: var(--text-secondary);
    transition: all 0.2s;
  }

  .action-btn:hover {
    background: rgba(255, 255, 255, 0.1);
    color: var(--text-primary);
  }

  .action-btn.delete:hover {
    background: rgba(229, 62, 62, 0.15);
    color: var(--error);
  }

  .empty-state {
    grid-column: span 2;
    text-align: center;
    padding: 64px 32px;
    color: var(--text-secondary);
  }

  .empty-state h3 {
    margin-top: 16px;
    color: var(--text-primary);
  }

  .empty-state p {
    margin: 8px 0 24px;
  }

  .modal-overlay {
    position: fixed;
    inset: 0;
    background: rgba(0, 0, 0, 0.7);
    display: flex;
    align-items: center;
    justify-content: center;
    z-index: 100;
  }

  .modal {
    width: 100%;
    max-width: 500px;
    background: var(--surface);
    border-radius: 20px;
    overflow: hidden;
  }

  .modal-header {
    padding: 24px;
    border-bottom: 1px solid var(--border);
    display: flex;
    justify-content: space-between;
    align-items: center;
  }

  .modal-header h2 {
    font-size: 18px;
    font-weight: 600;
  }

  .close-btn {
    font-size: 24px;
    color: var(--text-secondary);
  }

  .modal-body {
    padding: 24px;
  }

  .form-row {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 16px;
    margin-bottom: 16px;
  }

  .form-group {
    display: flex;
    flex-direction: column;
    gap: 8px;
  }

  .form-group label {
    font-size: 13px;
    font-weight: 600;
    color: var(--text-secondary);
  }

  .form-group input, .form-group select {
    padding: 12px;
    background: var(--card);
    border: 1px solid var(--border);
    border-radius: 10px;
    font-size: 14px;
    color: var(--text-primary);
  }

  .checkboxes {
    display: flex;
    gap: 24px;
  }

  .checkbox-label {
    display: flex;
    align-items: center;
    gap: 8px;
    font-size: 14px;
    cursor: pointer;
  }

  .modal-footer {
    padding: 24px;
    border-top: 1px solid var(--border);
    display: flex;
    justify-content: flex-end;
    gap: 12px;
  }

  .cancel-btn {
    padding: 12px 24px;
    border-radius: 10px;
    font-size: 14px;
    font-weight: 500;
    color: var(--text-secondary);
  }

  .save-btn {
    padding: 12px 24px;
    background: linear-gradient(135deg, var(--primary), var(--primary-dark));
    border-radius: 10px;
    font-size: 14px;
    font-weight: 600;
    color: #000;
  }
</style>
