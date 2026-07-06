/*
# VPN Application Database Schema

## Overview
Complete schema for a professional VPN application supporting:
- User authentication and profiles
- VPN server management
- VPN profiles and configurations
- Connection history and statistics
- Notifications

## Tables Created

### 1. users
- `id` (uuid, primary key) - references auth.users
- `email` (text, unique)
- `display_name` (text)
- `avatar_url` (text)
- `subscription_tier` (text, default 'free')
- `subscription_expires_at` (timestamptz)
- `is_active` (boolean, default true)
- `created_at` (timestamptz)
- `updated_at` (timestamptz)

### 2. vpn_servers
- `id` (uuid, primary key)
- `name` (text, not null)
- `hostname` (text, unique, not null)
- `ip_address` (text, not null)
- `port` (integer, default 51820)
- `country` (text, not null)
- `city` (text, not null)
- `country_code` (text, not null)
- `latitude` (decimal)
- `longitude` (decimal)
- `server_type` (text) - wireguard/openvpn
- `protocol` (text, default 'udp')
- `load` (integer, default 0) - 0-100
- `max_users` (integer, default 1000)
- `current_users` (integer, default 0)
- `ping_ms` (integer)
- `is_active` (boolean, default true)
- `is_premium` (boolean, default false)
- `is_maintenance` (boolean, default false)
- `public_key` (text) - WireGuard public key
- `features` (jsonb) - {"features": ["streaming", "p2p"]}
- `created_at` (timestamptz)
- `updated_at` (timestamptz)

### 3. vpn_profiles
- `id` (uuid, primary key)
- `user_id` (uuid, references users)
- `name` (text, not null)
- `server_id` (uuid, references vpn_servers)
- `protocol` (text, default 'wireguard')
- `config_data` (jsonb) - encrypted configuration
- `is_favorite` (boolean, default false)
- `last_used_at` (timestamptz)
- `created_at` (timestamptz)
- `updated_at` (timestamptz)

### 4. connection_history
- `id` (uuid, primary key)
- `user_id` (uuid, references users)
- `server_id` (uuid, references vpn_servers)
- `profile_id` (uuid, references vpn_profiles)
- `connected_at` (timestamptz)
- `disconnected_at` (timestamptz)
- `duration_seconds` (integer)
- `bytes_uploaded` (bigint)
- `bytes_downloaded` (bigint)
- `avg_ping_ms` (integer)
- `disconnect_reason` (text)
- `client_ip` (text)
- `client_country` (text)
- `created_at` (timestamptz)

### 5. user_statistics
- `id` (uuid, primary key)
- `user_id` (uuid, references users, unique)
- `total_connections` (integer, default 0)
- `total_time_seconds` (bigint, default 0)
- `total_bytes_uploaded` (bigint, default 0)
- `total_bytes_downloaded` (bigint, default 0)
- `longest_connection_seconds` (integer)
- `favorite_server_id` (uuid)
- `created_at` (timestamptz)
- `updated_at` (timestamptz)

### 6. notifications
- `id` (uuid, primary key)
- `user_id` (uuid, references users)
- `title` (text, not null)
- `message` (text, not null)
- `type` (text) - info/warning/error/success
- `is_read` (boolean, default false)
- `action_url` (text)
- `created_at` (timestamptz)

### 7. user_favorites
- `id` (uuid, primary key)
- `user_id` (uuid, references users)
- `server_id` (uuid, references vpn_servers)
- `created_at` (timestamptz)
- Unique constraint on (user_id, server_id)

## Security
- RLS enabled on all tables
- Owner-scoped policies for user data
- Authenticated-only access for sensitive tables
- Public read for vpn_servers (to allow browsing)
*/

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email text UNIQUE NOT NULL,
    display_name text,
    avatar_url text,
    subscription_tier text NOT NULL DEFAULT 'free',
    subscription_expires_at timestamptz,
    is_active boolean NOT NULL DEFAULT true,
    created_at timestamptz DEFAULT now(),
    updated_at timestamptz DEFAULT now()
);

-- VPN Servers table
CREATE TABLE IF NOT EXISTS vpn_servers (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name text NOT NULL,
    hostname text UNIQUE NOT NULL,
    ip_address text NOT NULL,
    port integer NOT NULL DEFAULT 51820,
    country text NOT NULL,
    city text NOT NULL,
    country_code text NOT NULL DEFAULT 'US',
    latitude decimal(10, 8),
    longitude decimal(11, 8),
    server_type text NOT NULL DEFAULT 'wireguard',
    protocol text NOT NULL DEFAULT 'udp',
    load integer NOT NULL DEFAULT 0 CHECK (load >= 0 AND load <= 100),
    max_users integer NOT NULL DEFAULT 1000,
    current_users integer NOT NULL DEFAULT 0,
    ping_ms integer,
    is_active boolean NOT NULL DEFAULT true,
    is_premium boolean NOT NULL DEFAULT false,
    is_maintenance boolean NOT NULL DEFAULT false,
    public_key text,
    features jsonb DEFAULT '[]'::jsonb,
    created_at timestamptz DEFAULT now(),
    updated_at timestamptz DEFAULT now()
);

-- VPN Profiles table
CREATE TABLE IF NOT EXISTS vpn_profiles (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name text NOT NULL,
    server_id uuid REFERENCES vpn_servers(id) ON DELETE SET NULL,
    protocol text NOT NULL DEFAULT 'wireguard',
    config_data jsonb NOT NULL DEFAULT '{}'::jsonb,
    is_favorite boolean NOT NULL DEFAULT false,
    last_used_at timestamptz,
    created_at timestamptz DEFAULT now(),
    updated_at timestamptz DEFAULT now()
);

-- Connection History table
CREATE TABLE IF NOT EXISTS connection_history (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    server_id uuid REFERENCES vpn_servers(id) ON DELETE SET NULL,
    profile_id uuid REFERENCES vpn_profiles(id) ON DELETE SET NULL,
    connected_at timestamptz NOT NULL,
    disconnected_at timestamptz,
    duration_seconds integer,
    bytes_uploaded bigint DEFAULT 0,
    bytes_downloaded bigint DEFAULT 0,
    avg_ping_ms integer,
    disconnect_reason text,
    client_ip text,
    client_country text,
    created_at timestamptz DEFAULT now()
);

-- User Statistics table
CREATE TABLE IF NOT EXISTS user_statistics (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE UNIQUE,
    total_connections integer NOT NULL DEFAULT 0,
    total_time_seconds bigint NOT NULL DEFAULT 0,
    total_bytes_uploaded bigint NOT NULL DEFAULT 0,
    total_bytes_downloaded bigint NOT NULL DEFAULT 0,
    longest_connection_seconds integer DEFAULT 0,
    favorite_server_id uuid REFERENCES vpn_servers(id) ON DELETE SET NULL,
    created_at timestamptz DEFAULT now(),
    updated_at timestamptz DEFAULT now()
);

-- Notifications table
CREATE TABLE IF NOT EXISTS notifications (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title text NOT NULL,
    message text NOT NULL,
    type text NOT NULL DEFAULT 'info',
    is_read boolean NOT NULL DEFAULT false,
    action_url text,
    created_at timestamptz DEFAULT now()
);

-- User Favorites table
CREATE TABLE IF NOT EXISTS user_favorites (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    server_id uuid NOT NULL REFERENCES vpn_servers(id) ON DELETE CASCADE,
    created_at timestamptz DEFAULT now(),
    UNIQUE(user_id, server_id)
);

-- Enable RLS on all tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE vpn_servers ENABLE ROW LEVEL SECURITY;
ALTER TABLE vpn_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE connection_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_statistics ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_favorites ENABLE ROW LEVEL SECURITY;

-- Users policies (owner-scoped)
DROP POLICY IF EXISTS "select_own_users" ON users;
CREATE POLICY "select_own_users" ON users FOR SELECT
    TO authenticated USING (auth.uid() = id);

DROP POLICY IF EXISTS "insert_own_users" ON users;
CREATE POLICY "insert_own_users" ON users FOR INSERT
    TO authenticated WITH CHECK (auth.uid() = id);

DROP POLICY IF EXISTS "update_own_users" ON users;
CREATE POLICY "update_own_users" ON users FOR UPDATE
    TO authenticated USING (auth.uid() = id) WITH CHECK (auth.uid() = id);

-- VPN Servers policies (public read for browsing, admin write)
DROP POLICY IF EXISTS "read_vpn_servers" ON vpn_servers;
CREATE POLICY "read_vpn_servers" ON vpn_servers FOR SELECT
    TO authenticated, anon USING (true);

-- VPN Profiles policies (owner-scoped)
DROP POLICY IF EXISTS "select_own_profiles" ON vpn_profiles;
CREATE POLICY "select_own_profiles" ON vpn_profiles FOR SELECT
    TO authenticated USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "insert_own_profiles" ON vpn_profiles;
CREATE POLICY "insert_own_profiles" ON vpn_profiles FOR INSERT
    TO authenticated WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "update_own_profiles" ON vpn_profiles;
CREATE POLICY "update_own_profiles" ON vpn_profiles FOR UPDATE
    TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "delete_own_profiles" ON vpn_profiles;
CREATE POLICY "delete_own_profiles" ON vpn_profiles FOR DELETE
    TO authenticated USING (auth.uid() = user_id);

-- Connection History policies (owner-scoped)
DROP POLICY IF EXISTS "select_own_history" ON connection_history;
CREATE POLICY "select_own_history" ON connection_history FOR SELECT
    TO authenticated USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "insert_own_history" ON connection_history;
CREATE POLICY "insert_own_history" ON connection_history FOR INSERT
    TO authenticated WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "update_own_history" ON connection_history;
CREATE POLICY "update_own_history" ON connection_history FOR UPDATE
    TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "delete_own_history" ON connection_history;
CREATE POLICY "delete_own_history" ON connection_history FOR DELETE
    TO authenticated USING (auth.uid() = user_id);

-- User Statistics policies (owner-scoped)
DROP POLICY IF EXISTS "select_own_stats" ON user_statistics;
CREATE POLICY "select_own_stats" ON user_statistics FOR SELECT
    TO authenticated USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "insert_own_stats" ON user_statistics;
CREATE POLICY "insert_own_stats" ON user_statistics FOR INSERT
    TO authenticated WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "update_own_stats" ON user_statistics;
CREATE POLICY "update_own_stats" ON user_statistics FOR UPDATE
    TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

-- Notifications policies (owner-scoped)
DROP POLICY IF EXISTS "select_own_notifications" ON notifications;
CREATE POLICY "select_own_notifications" ON notifications FOR SELECT
    TO authenticated USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "insert_own_notifications" ON notifications;
CREATE POLICY "insert_own_notifications" ON notifications FOR INSERT
    TO authenticated WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "update_own_notifications" ON notifications;
CREATE POLICY "update_own_notifications" ON notifications FOR UPDATE
    TO authenticated USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "delete_own_notifications" ON notifications;
CREATE POLICY "delete_own_notifications" ON notifications FOR DELETE
    TO authenticated USING (auth.uid() = user_id);

-- User Favorites policies (owner-scoped)
DROP POLICY IF EXISTS "select_own_favorites" ON user_favorites;
CREATE POLICY "select_own_favorites" ON user_favorites FOR SELECT
    TO authenticated USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "insert_own_favorites" ON user_favorites;
CREATE POLICY "insert_own_favorites" ON user_favorites FOR INSERT
    TO authenticated WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "delete_own_favorites" ON user_favorites;
CREATE POLICY "delete_own_favorites" ON user_favorites FOR DELETE
    TO authenticated USING (auth.uid() = user_id);

-- Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_vpn_servers_country ON vpn_servers(country);
CREATE INDEX IF NOT EXISTS idx_vpn_servers_active ON vpn_servers(is_active);
CREATE INDEX IF NOT EXISTS idx_vpn_servers_premium ON vpn_servers(is_premium);
CREATE INDEX IF NOT EXISTS idx_connection_history_user ON connection_history(user_id);
CREATE INDEX IF NOT EXISTS idx_connection_history_server ON connection_history(server_id);
CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_user_favorites_user ON user_favorites(user_id);
CREATE INDEX IF NOT EXISTS idx_vpn_profiles_user ON vpn_profiles(user_id);

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION updated_at_trigger()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply updated_at triggers
DROP TRIGGER IF EXISTS update_users_updated_at ON users;
CREATE TRIGGER update_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION updated_at_trigger();

DROP TRIGGER IF EXISTS update_vpn_servers_updated_at ON vpn_servers;
CREATE TRIGGER update_vpn_servers_updated_at
    BEFORE UPDATE ON vpn_servers
    FOR EACH ROW EXECUTE FUNCTION updated_at_trigger();

DROP TRIGGER IF EXISTS update_vpn_profiles_updated_at ON vpn_profiles;
CREATE TRIGGER update_vpn_profiles_updated_at
    BEFORE UPDATE ON vpn_profiles
    FOR EACH ROW EXECUTE FUNCTION updated_at_trigger();

DROP TRIGGER IF EXISTS update_user_statistics_updated_at ON user_statistics;
CREATE TRIGGER update_user_statistics_updated_at
    BEFORE UPDATE ON user_statistics
    FOR EACH ROW EXECUTE FUNCTION updated_at_trigger();