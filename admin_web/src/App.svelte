<script>
  import { onMount } from 'svelte';
  import { supabase } from './lib/supabase';
  import Login from './pages/Login.svelte';
  import Dashboard from './pages/Dashboard.svelte';
  import Servers from './pages/Servers.svelte';
  import Users from './pages/Users.svelte';
  import Settings from './pages/Settings.svelte';

  let isAuthenticated = false;
  let isLoading = true;
  let currentPage = 'dashboard';

  onMount(async () => {
    const { data: { session } } = await supabase.auth.getSession();
    isAuthenticated = !!session;

    supabase.auth.onAuthStateChange((event, session) => {
      isAuthenticated = !!session;
    });

    isLoading = false;
  });

  function handleLogin() {
    isAuthenticated = true;
  }

  function handleLogout() {
    supabase.auth.signOut();
    isAuthenticated = false;
  }

  function navigate(page) {
    currentPage = page;
  }
</script>

{#if isLoading}
  <div class="loading-screen">
    <div class="spinner"></div>
  </div>
{:else if !isAuthenticated}
  <Login onLogin={handleLogin} />
{:else}
  <div class="app-container">
    <aside class="sidebar">
      <div class="sidebar__header">
        <div class="logo">
          <svg width="32" height="32" viewBox="0 0 32 32" fill="none">
            <rect width="32" height="32" rx="8" fill="url(#gradient)"/>
            <path d="M16 6C10.486 6 6 10.486 6 16C6 21.514 10.486 26 16 26C21.514 26 26 21.514 26 16C26 10.486 21.514 6 16 6ZM16 24C11.589 24 8 20.411 8 16C8 11.589 11.589 8 16 8C20.411 8 24 11.589 24 16C24 20.411 20.411 24 16 24Z" fill="white"/>
            <path d="M16 10C12.691 10 10 12.691 10 16C10 19.309 12.691 22 16 22C19.309 22 22 19.309 22 16C22 12.691 19.309 10 16 10ZM16 20C13.794 20 12 18.206 12 16C12 13.794 13.794 12 16 12C18.206 12 20 13.794 20 16C20 18.206 18.206 20 16 20Z" fill="white"/>
            <path d="M16 14C14.895 14 14 14.895 14 16C14 17.105 14.895 18 16 18C17.105 18 18 17.105 18 16C18 14.895 17.105 14 16 14Z" fill="white"/>
            <defs>
              <linearGradient id="gradient" x1="0" y1="0" x2="32" y2="32" gradientUnits="userSpaceOnUse">
                <stop stop-color="#00D4AA"/>
                <stop offset="1" stop-color="#00E5BB"/>
              </linearGradient>
            </defs>
          </svg>
          <span class="logo__text">MonVPN Admin</span>
        </div>
      </div>

      <nav class="sidebar__nav">
        <button class="nav-item" class:active={currentPage === 'dashboard'} on:click={() => navigate('dashboard')}>
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <rect x="3" y="3" width="7" height="7" rx="1"/>
            <rect x="14" y="3" width="7" height="7" rx="1"/>
            <rect x="3" y="14" width="7" height="7" rx="1"/>
            <rect x="14" y="14" width="7" height="7" rx="1"/>
          </svg>
          Dashboard
        </button>
        <button class="nav-item" class:active={currentPage === 'servers'} on:click={() => navigate('servers')}>
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <rect x="2" y="2" width="20" height="8" rx="2"/>
            <rect x="2" y="14" width="20" height="8" rx="2"/>
            <circle cx="6" cy="6" r="1" fill="currentColor"/>
            <circle cx="6" cy="18" r="1" fill="currentColor"/>
          </svg>
          Servers
        </button>
        <button class="nav-item" class:active={currentPage === 'users'} on:click={() => navigate('users')}>
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/>
            <circle cx="9" cy="7" r="4"/>
            <path d="M23 21v-2a4 4 0 0 0-3-3.87"/>
            <path d="M16 3.13a4 4 0 0 1 0 7.75"/>
          </svg>
          Users
        </button>
        <button class="nav-item" class:active={currentPage === 'settings'} on:click={() => navigate('settings')}>
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <circle cx="12" cy="12" r="3"/>
            <path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 1 2.83 0l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 2 2 2 2 0 0 1-2 2h-.09a1.65 1.65 0 0 0-1.51 1z"/>
          </svg>
          Settings
        </button>
      </nav>

      <div class="sidebar__footer">
        <button class="nav-item logout" on:click={handleLogout}>
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/>
            <polyline points="16 17 21 12 16 7"/>
            <line x1="21" y1="12" x2="9" y2="12"/>
          </svg>
          Logout
        </button>
      </div>
    </aside>

    <main class="main-content">
      {#if currentPage === 'dashboard'}
        <Dashboard />
      {:else if currentPage === 'servers'}
        <Servers />
      {:else if currentPage === 'users'}
        <Users />
      {:else if currentPage === 'settings'}
        <Settings />
      {/if}
    </main>
  </div>
{/if}

<style>
  .loading-screen {
    min-height: 100vh;
    display: flex;
    align-items: center;
    justify-content: center;
    background: var(--background);
  }

  .spinner {
    width: 48px;
    height: 48px;
    border: 3px solid var(--surface);
    border-top-color: var(--primary);
    border-radius: 50%;
    animation: spin 1s linear infinite;
  }

  @keyframes spin {
    to { transform: rotate(360deg); }
  }

  .app-container {
    display: flex;
    min-height: 100vh;
  }

  .sidebar {
    width: 260px;
    background: var(--surface);
    border-right: 1px solid var(--border);
    display: flex;
    flex-direction: column;
  }

  .sidebar__header {
    padding: 24px;
    border-bottom: 1px solid var(--border);
  }

  .logo {
    display: flex;
    align-items: center;
    gap: 12px;
  }

  .logo__text {
    font-size: 18px;
    font-weight: 700;
    color: var(--text-primary);
  }

  .sidebar__nav {
    flex: 1;
    padding: 16px 12px;
    display: flex;
    flex-direction: column;
    gap: 4px;
  }

  .nav-item {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 12px 16px;
    border-radius: 12px;
    color: var(--text-secondary);
    font-size: 14px;
    font-weight: 500;
    transition: all 0.2s;
  }

  .nav-item:hover {
    background: rgba(255, 255, 255, 0.05);
    color: var(--text-primary);
  }

  .nav-item.active {
    background: linear-gradient(135deg, var(--primary), var(--primary-dark));
    color: white;
  }

  .sidebar__footer {
    padding: 16px 12px;
    border-top: 1px solid var(--border);
  }

  .nav-item.logout {
    color: var(--error);
  }

  .nav-item.logout:hover {
    background: rgba(229, 62, 62, 0.1);
  }

  .main-content {
    flex: 1;
    overflow-y: auto;
  }
</style>
