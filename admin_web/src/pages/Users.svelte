<script>
  import { onMount } from 'svelte';
  import { supabase } from '../lib/supabase';

  let users = [];
  let searchQuery = '';
  let filterTier = 'all';

  onMount(async () => {
    await loadUsers();
  });

  async function loadUsers() {
    const { data } = await supabase
      .from('users')
      .select('*')
      .order('created_at', { ascending: false });
    users = data || [];
  }

  async function toggleUserStatus(user) {
    await supabase
      .from('users')
      .update({ is_active: !user.is_active })
      .eq('id', user.id);
    await loadUsers();
  }

  async function updateUserTier(user, tier) {
    await supabase
      .from('users')
      .update({ subscription_tier: tier })
      .eq('id', user.id);
    await loadUsers();
  }

  function formatDate(date) {
    return new Date(date).toLocaleDateString('en-US', {
      year: 'numeric',
      month: 'short',
      day: 'numeric',
    });
  }

  $: filteredUsers = users.filter(u => {
    const matchesSearch = u.email.toLowerCase().includes(searchQuery.toLowerCase()) ||
                          (u.display_name && u.display_name.toLowerCase().includes(searchQuery.toLowerCase()));
    const matchesTier = filterTier === 'all' || u.subscription_tier === filterTier;
    return matchesSearch && matchesTier;
  });

  $: stats = {
    total: users.length,
    free: users.filter(u => u.subscription_tier === 'free').length,
    premium: users.filter(u => u.subscription_tier === 'premium').length,
    active: users.filter(u => u.is_active).length,
  };
</script>

<div class="users-page">
  <header class="page-header">
    <div>
      <h1>Users</h1>
      <p>Manage your user accounts</p>
    </div>
  </header>

  <div class="stats-bar">
    <div class="stat">
      <span class="stat-value">{stats.total}</span>
      <span class="stat-label">Total Users</span>
    </div>
    <div class="stat">
      <span class="stat-value" style="color: var(--success)">{stats.active}</span>
      <span class="stat-label">Active</span>
    </div>
    <div class="stat">
      <span class="stat-value" style="color: var(--warning)">{stats.premium}</span>
      <span class="stat-label">Premium</span>
    </div>
    <div class="stat">
      <span class="stat-value" style="color: var(--text-secondary)">{stats.free}</span>
      <span class="stat-label">Free</span>
    </div>
  </div>

  <div class="filters-bar">
    <div class="search-box">
      <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
        <circle cx="11" cy="11" r="8"/>
        <line x1="21" y1="21" x2="16.65" y2="16.65"/>
      </svg>
      <input type="text" placeholder="Search users..." bind:value={searchQuery} />
    </div>

    <div class="filter-tabs">
      <button class:active={filterTier === 'all'} on:click={() => filterTier = 'all'}>All</button>
      <button class:active={filterTier === 'free'} on:click={() => filterTier = 'free'}>Free</button>
      <button class:active={filterTier === 'premium'} on:click={() => filterTier = 'premium'}>Premium</button>
    </div>
  </div>

  <div class="table-container">
    <table class="users-table">
      <thead>
        <tr>
          <th>User</th>
          <th>Tier</th>
          <th>Status</th>
          <th>Joined</th>
          <th>Actions</th>
        </tr>
      </thead>
      <tbody>
        {#each filteredUsers as user}
          <tr>
            <td>
              <div class="user-cell">
                <div class="avatar">
                  {user.display_name ? user.display_name[0].toUpperCase() : user.email[0].toUpperCase()}
                </div>
                <div>
                  <span class="user-name">{user.display_name || 'No name'}</span>
                  <span class="user-email">{user.email}</span>
                </div>
              </div>
            </td>
            <td>
              <select
                class="tier-select"
                value={user.subscription_tier}
                on:change={(e) => updateUserTier(user, e.target.value)}
              >
                <option value="free">Free</option>
                <option value="premium">Premium</option>
              </select>
            </td>
            <td>
              <span class="status-badge" class:active={user.is_active} class:inactive={!user.is_active}>
                {user.is_active ? 'Active' : 'Inactive'}
              </span>
            </td>
            <td>
              <span class="date">{formatDate(user.created_at)}</span>
            </td>
            <td>
              <div class="actions">
                <button
                  class="action-btn"
                  class:danger={user.is_active}
                  on:click={() => toggleUserStatus(user)}
                  title={user.is_active ? 'Deactivate' : 'Activate'}
                >
                  {#if user.is_active}
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                      <circle cx="12" cy="12" r="10"/>
                      <line x1="4.93" y1="4.93" x2="19.07" y2="19.07"/>
                    </svg>
                  {:else}
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                      <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/>
                      <polyline points="22 4 12 14.01 9 11.01"/>
                    </svg>
                  {/if}
                </button>
              </div>
            </td>
          </tr>
        {:else}
          <tr>
            <td colspan="5" class="empty-cell">
              <div class="empty-state">
                <svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                  <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/>
                  <circle cx="9" cy="7" r="4"/>
                  <path d="M23 21v-2a4 4 0 0 0-3-3.87"/>
                  <path d="M16 3.13a4 4 0 0 1 0 7.75"/>
                </svg>
                <p>No users found</p>
              </div>
            </td>
          </tr>
        {/each}
      </tbody>
    </table>
  </div>
</div>

<style>
  .users-page {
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

  .stats-bar {
    display: flex;
    gap: 24px;
    margin-bottom: 24px;
  }

  .stat {
    padding: 16px 24px;
    background: var(--surface);
    border-radius: 12px;
  }

  .stat-value {
    display: block;
    font-size: 24px;
    font-weight: 700;
  }

  .stat-label {
    font-size: 13px;
    color: var(--text-secondary);
  }

  .filters-bar {
    display: flex;
    justify-content: space-between;
    margin-bottom: 24px;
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
    width: 250px;
  }

  .filter-tabs {
    display: flex;
    gap: 8px;
  }

  .filter-tabs button {
    padding: 10px 20px;
    border-radius: 10px;
    font-size: 14px;
    font-weight: 500;
    color: var(--text-secondary);
    background: var(--surface);
    transition: all 0.2s;
  }

  .filter-tabs button.active {
    background: var(--primary);
    color: #000;
  }

  .table-container {
    background: var(--surface);
    border-radius: 16px;
    overflow: hidden;
  }

  .users-table {
    width: 100%;
    border-collapse: collapse;
  }

  .users-table th {
    padding: 16px 20px;
    text-align: left;
    font-size: 12px;
    font-weight: 600;
    color: var(--text-secondary);
    text-transform: uppercase;
    letter-spacing: 0.05em;
    border-bottom: 1px solid var(--border);
  }

  .users-table td {
    padding: 16px 20px;
    border-bottom: 1px solid var(--border);
  }

  .user-cell {
    display: flex;
    align-items: center;
    gap: 12px;
  }

  .avatar {
    width: 40px;
    height: 40px;
    border-radius: 12px;
    background: linear-gradient(135deg, var(--primary), var(--primary-dark));
    display: flex;
    align-items: center;
    justify-content: center;
    font-weight: 700;
    color: #000;
  }

  .user-name {
    display: block;
    font-weight: 600;
  }

  .user-email {
    font-size: 13px;
    color: var(--text-secondary);
  }

  .tier-select {
    padding: 8px 12px;
    background: var(--card);
    border: 1px solid var(--border);
    border-radius: 8px;
    color: var(--text-primary);
    font-size: 13px;
  }

  .status-badge {
    padding: 6px 12px;
    border-radius: 6px;
    font-size: 12px;
    font-weight: 600;
  }

  .status-badge.active {
    background: rgba(72, 187, 120, 0.15);
    color: var(--success);
  }

  .status-badge.inactive {
    background: rgba(160, 174, 192, 0.15);
    color: var(--text-secondary);
  }

  .date {
    font-size: 13px;
    color: var(--text-secondary);
  }

  .actions {
    display: flex;
    gap: 8px;
  }

  .action-btn {
    padding: 8px;
    border-radius: 8px;
    background: rgba(255, 255, 255, 0.05);
    color: var(--text-secondary);
    transition: all 0.2s;
  }

  .action-btn:hover {
    background: rgba(72, 187, 120, 0.15);
    color: var(--success);
  }

  .action-btn.danger:hover {
    background: rgba(229, 62, 62, 0.15);
    color: var(--error);
  }

  .empty-cell {
    padding: 64px !important;
  }

  .empty-state {
    text-align: center;
    color: var(--text-secondary);
  }

  .empty-state p {
    margin-top: 16px;
  }
</style>
