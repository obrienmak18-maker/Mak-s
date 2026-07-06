<script>
  import { supabase } from '../lib/supabase';

  let email = '';
  let password = '';
  let isLoading = false;
  let error = '';

  async function handleLogin() {
    if (!email || !password) {
      error = 'Please fill in all fields';
      return;
    }

    isLoading = true;
    error = '';

    const { error: authError } = await supabase.auth.signInWithPassword({
      email,
      password,
    });

    isLoading = false;

    if (authError) {
      error = authError.message;
    } else {
      // Parent will handle state update via auth state change
    }
  }
</script>

<div class="login-container">
  <div class="login-card">
    <div class="login-header">
      <svg width="64" height="64" viewBox="0 0 32 32" fill="none">
        <rect width="32" height="32" rx="8" fill="url(#gradient2)"/>
        <path d="M16 6C10.486 6 6 10.486 6 16C6 21.514 10.486 26 16 26C21.514 26 26 21.514 26 16C26 10.486 21.514 6 16 6ZM16 24C11.589 24 8 20.411 8 16C8 11.589 11.589 8 16 8C20.411 8 24 11.589 24 16C24 20.411 20.411 24 16 24Z" fill="white"/>
        <path d="M16 10C12.691 10 10 12.691 10 16C10 19.309 12.691 22 16 22C19.309 22 22 19.309 22 16C22 12.691 19.309 10 16 10ZM16 20C13.794 20 12 18.206 12 16C12 13.794 13.794 12 16 12C18.206 12 20 13.794 20 16C20 18.206 18.206 20 16 20Z" fill="white"/>
        <defs>
          <linearGradient id="gradient2" x1="0" y1="0" x2="32" y2="32" gradientUnits="userSpaceOnUse">
            <stop stop-color="#00D4AA"/>
            <stop offset="1" stop-color="#00E5BB"/>
          </linearGradient>
        </defs>
      </svg>
      <h1>MonVPN Admin</h1>
      <p>Sign in to access the admin panel</p>
    </div>

    <form on:submit|preventDefault={handleLogin} class="login-form">
      {#if error}
        <div class="error-message">{error}</div>
      {/if}

      <div class="form-group">
        <label for="email">Email</label>
        <input
          type="email"
          id="email"
          bind:value={email}
          placeholder="admin@monvpn.app"
          required
        />
      </div>

      <div class="form-group">
        <label for="password">Password</label>
        <input
          type="password"
          id="password"
          bind:value={password}
          placeholder="Enter your password"
          required
        />
      </div>

      <button type="submit" class="login-btn" disabled={isLoading}>
        {#if isLoading}
          <span class="spinner"></span>
          Signing in...
        {:else}
          Sign In
        {/if}
      </button>
    </form>
  </div>
</div>

<style>
  .login-container {
    min-height: 100vh;
    display: flex;
    align-items: center;
    justify-content: center;
    padding: 24px;
  }

  .login-card {
    width: 100%;
    max-width: 400px;
    background: var(--surface);
    border-radius: 24px;
    padding: 40px;
    box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
  }

  .login-header {
    text-align: center;
    margin-bottom: 32px;
  }

  .login-header h1 {
    font-size: 24px;
    font-weight: 700;
    margin-top: 16px;
  }

  .login-header p {
    color: var(--text-secondary);
    margin-top: 8px;
    font-size: 14px;
  }

  .login-form {
    display: flex;
    flex-direction: column;
    gap: 20px;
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

  .form-group input {
    padding: 14px 16px;
    background: var(--card);
    border: 1px solid var(--border);
    border-radius: 12px;
    font-size: 15px;
    color: var(--text-primary);
    transition: border-color 0.2s;
  }

  .form-group input:focus {
    border-color: var(--primary);
  }

  .error-message {
    padding: 12px 16px;
    background: rgba(229, 62, 62, 0.1);
    border: 1px solid rgba(229, 62, 62, 0.3);
    border-radius: 12px;
    color: var(--error);
    font-size: 14px;
  }

  .login-btn {
    width: 100%;
    padding: 14px;
    background: linear-gradient(135deg, var(--primary), var(--primary-dark));
    border-radius: 12px;
    font-size: 15px;
    font-weight: 600;
    color: #000;
    transition: transform 0.2s, box-shadow 0.2s;
  }

  .login-btn:hover:not(:disabled) {
    transform: translateY(-2px);
    box-shadow: 0 8px 24px rgba(0, 212, 170, 0.3);
  }

  .login-btn:disabled {
    opacity: 0.7;
    cursor: not-allowed;
  }

  .login-btn .spinner {
    display: inline-block;
    width: 14px;
    height: 14px;
    border: 2px solid rgba(0, 0, 0, 0.3);
    border-top-color: #000;
    border-radius: 50%;
    margin-right: 8px;
    animation: spin 1s linear infinite;
  }

  @keyframes spin {
    to { transform: rotate(360deg); }
  }
</style>
