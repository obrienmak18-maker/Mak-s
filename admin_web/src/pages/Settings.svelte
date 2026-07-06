<script>
  import { onMount } from 'svelte';
  import { supabase } from '../lib/supabase';

  let settings = {
    app_name: 'MonVPN',
    default_port: 51820,
    default_protocol: 'wireguard',
    auto_assign_servers: true,
    max_connections_per_user: 5,
    session_timeout: 3600,
    kill_switch_enabled: true,
    dns_leak_protection: true,
  };

  let isLoading = false;
  let savedMessage = '';

  async function saveSettings() {
    isLoading = true;
    // In a real app, this would save to a settings table
    await new Promise(r => setTimeout(r, 1000));
    isLoading = false;
    savedMessage = 'Settings saved successfully!';
    setTimeout(() => savedMessage = '', 3000);
  }
</script>

<div class="settings-page">
  <header class="page-header">
    <div>
      <h1>Settings</h1>
      <p>Configure your VPN application settings</p>
    </div>
  </header>

  <div class="settings-grid">
    <div class="settings-card">
      <div class="card-header">
        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <circle cx="12" cy="12" r="3"/>
          <path d="M12 1v6m0 6v6m5.2-14.2l-4.2 4.2m0 6l4.2 4.2M23 12h-6m-6 0H1m14.2 5.2l4.2 4.2M5.8 5.8l4.2 4.2m0 6l-4.2 4.2"/>
        </svg>
        <h2>General Settings</h2>
      </div>
      <div class="card-body">
        <div class="setting-item">
          <div class="setting-info">
            <span class="setting-label">App Name</span>
            <span class="setting-desc">Display name for the application</span>
          </div>
          <input type="text" class="setting-input" bind:value={settings.app_name} />
        </div>

        <div class="setting-item">
          <div class="setting-info">
            <span class="setting-label">Default Port</span>
            <span class="setting-desc">Default port for new servers</span>
          </div>
          <input type="number" class="setting-input" bind:value={settings.default_port} />
        </div>

        <div class="setting-item">
          <div class="setting-info">
            <span class="setting-label">Default Protocol</span>
            <span class="setting-desc">Protocol for VPN connections</span>
          </div>
          <select class="setting-input" bind:value={settings.default_protocol}>
            <option value="wireguard">WireGuard</option>
            <option value="openvpn">OpenVPN</option>
          </select>
        </div>

        <div class="setting-item">
          <div class="setting-info">
            <span class="setting-label">Max Connections Per User</span>
            <span class="setting-desc">Maximum simultaneous connections</span>
          </div>
          <input type="number" class="setting-input" bind:value={settings.max_connections_per_user} />
        </div>
      </div>
    </div>

    <div class="settings-card">
      <div class="card-header">
        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>
        </svg>
        <h2>Security Settings</h2>
      </div>
      <div class="card-body">
        <div class="setting-item toggle">
          <div class="setting-info">
            <span class="setting-label">Kill Switch</span>
            <span class="setting-desc">Block traffic if VPN disconnects</span>
          </div>
          <label class="toggle-switch">
            <input type="checkbox" bind:checked={settings.kill_switch_enabled} />
            <span class="toggle-slider"></span>
          </label>
        </div>

        <div class="setting-item toggle">
          <div class="setting-info">
            <span class="setting-label">DNS Leak Protection</span>
            <span class="setting-desc">Prevent DNS queries outside VPN</span>
          </div>
          <label class="toggle-switch">
            <input type="checkbox" bind:checked={settings.dns_leak_protection} />
            <span class="toggle-slider"></span>
          </label>
        </div>

        <div class="setting-item">
          <div class="setting-info">
            <span class="setting-label">Session Timeout (seconds)</span>
            <span class="setting-desc">Auto-disconnect after inactivity</span>
          </div>
          <input type="number" class="setting-input" bind:value={settings.session_timeout} />
        </div>
      </div>
    </div>

    <div class="settings-card">
      <div class="card-header">
        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <rect x="2" y="3" width="20" height="14" rx="2"/>
          <line x1="8" y1="21" x2="16" y2="21"/>
          <line x1="12" y1="17" x2="12" y2="21"/>
        </svg>
        <h2>Automation</h2>
      </div>
      <div class="card-body">
        <div class="setting-item toggle">
          <div class="setting-info">
            <span class="setting-label">Auto-Assign Best Server</span>
            <span class="setting-desc">Automatically select optimal server</span>
          </div>
          <label class="toggle-switch">
            <input type="checkbox" bind:checked={settings.auto_assign_servers} />
            <span class="toggle-slider"></span>
          </label>
        </div>
      </div>
    </div>
  </div>

  <div class="save-section">
    {#if savedMessage}
      <div class="saved-message">{savedMessage}</div>
    {/if}
    <button class="save-btn" on:click={saveSettings} disabled={isLoading}>
      {#if isLoading}
        <span class="spinner"></span>
        Saving...
      {:else}
        Save Changes
      {/if}
    </button>
  </div>
</div>

<style>
  .settings-page {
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

  .settings-grid {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(400px, 1fr));
    gap: 24px;
  }

  .settings-card {
    background: var(--surface);
    border-radius: 16px;
    overflow: hidden;
  }

  .card-header {
    padding: 20px 24px;
    border-bottom: 1px solid var(--border);
    display: flex;
    align-items: center;
    gap: 12px;
  }

  .card-header h2 {
    font-size: 16px;
    font-weight: 600;
  }

  .card-body {
    padding: 8px;
  }

  .setting-item {
    padding: 16px;
    border-radius: 12px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    transition: background 0.2s;
  }

  .setting-item:hover {
    background: rgba(255, 255, 255, 0.03);
  }

  .setting-info {
    display: flex;
    flex-direction: column;
    gap: 4px;
  }

  .setting-label {
    font-weight: 500;
  }

  .setting-desc {
    font-size: 13px;
    color: var(--text-secondary);
  }

  .setting-input {
    padding: 10px 14px;
    background: var(--card);
    border: 1px solid var(--border);
    border-radius: 10px;
    color: var(--text-primary);
    font-size: 14px;
    min-width: 140px;
    max-width: 200px;
  }

  .toggle-switch {
    position: relative;
    width: 50px;
    height: 28px;
    display: inline-block;
  }

  .toggle-switch input {
    opacity: 0;
    width: 0;
    height: 0;
  }

  .toggle-slider {
    position: absolute;
    cursor: pointer;
    inset: 0;
    background: var(--card);
    border-radius: 14px;
    transition: 0.3s;
  }

  .toggle-slider::before {
    position: absolute;
    content: "";
    height: 22px;
    width: 22px;
    left: 3px;
    bottom: 3px;
    background: var(--text-secondary);
    border-radius: 50%;
    transition: 0.3s;
  }

  .toggle-switch input:checked + .toggle-slider {
    background: var(--primary);
  }

  .toggle-switch input:checked + .toggle-slider::before {
    transform: translateX(22px);
    background: white;
  }

  .save-section {
    margin-top: 32px;
    display: flex;
    justify-content: flex-end;
    align-items: center;
    gap: 16px;
  }

  .saved-message {
    padding: 10px 20px;
    background: rgba(72, 187, 120, 0.15);
    border-radius: 10px;
    color: var(--success);
    font-weight: 500;
  }

  .save-btn {
    padding: 14px 32px;
    background: linear-gradient(135deg, var(--primary), var(--primary-dark));
    border-radius: 12px;
    font-size: 15px;
    font-weight: 600;
    color: #000;
    display: flex;
    align-items: center;
    gap: 8px;
  }

  .save-btn:disabled {
    opacity: 0.7;
    cursor: not-allowed;
  }

  .spinner {
    width: 16px;
    height: 16px;
    border: 2px solid rgba(0, 0, 0, 0.3);
    border-top-color: #000;
    border-radius: 50%;
    animation: spin 1s linear infinite;
  }

  @keyframes spin {
    to { transform: rotate(360deg); }
  }
</style>
