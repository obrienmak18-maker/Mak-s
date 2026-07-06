# MonVPN - Professional VPN Application

MonVPN is a complete, production-ready VPN application featuring a Flutter mobile app, Node.js backend API, and web admin panel.

## Project Structure

```
monvpn/
├── flutter_app/          # Flutter mobile application
├── backend/              # Node.js API server
├── admin_web/            # Svelte admin dashboard
```

## Features

### Mobile App (Flutter)
- Complete VPN client with modern UI
- 15+ screens including Dashboard, Servers, History, Statistics
- Real-time connection monitoring
- WireGuard/OpenVPN protocol support (architecture ready)
- Import/Export VPN profiles (.monvpn format)
- Dark/Light theme support
- Multi-language support
- Secure token storage (Flutter Secure Storage)

### Backend API (Node.js)
- RESTful API with Express.js
- JWT authentication
- Supabase integration for database
- WebSocket support for real-time stats
- Complete CRUD operations for servers, users, profiles

### Admin Panel (Svelte)
- Modern dashboard with real-time stats
- Server management (add, edit, delete, toggle status)
- User management with subscription tiers
- Connection monitoring
- Settings configuration

## Technology Stack

| Component | Technology |
|-----------|------------|
| Mobile | Flutter 3.0+, Dart |
| Backend | Node.js 18+, Express.js |
| Database | Supabase (PostgreSQL) |
| Admin Panel | Svelte 4, Vite |
| Auth | Supabase Auth, JWT |
| API Protocol | REST, WebSocket |

## Environment Variables

### Backend (.env)
```env
PORT=3000
SUPABASE_URL=your_supabase_url
SUPABASE_SERVICE_ROLE_KEY=your_service_role_key
JWT_SECRET=your_jwt_secret
CORS_ORIGIN=*
```

### Flutter (.env)
```env
SUPABASE_URL=your_supabase_url
SUPABASE_ANON_KEY=your_anon_key
```

### Admin Panel (.env)
```env
VITE_SUPABASE_URL=your_supabase_url
VITE_SUPABASE_ANON_KEY=your_anon_key
```

## Installation

### Prerequisites
- Node.js 18+
- Flutter 3.0+
- Supabase account

### Setup Steps

1. **Database Setup**
   - The Supabase migration has been applied automatically
   - Tables: users, vpn_servers, vpn_profiles, connection_history, user_statistics, notifications, user_favorites

2. **Backend Setup**
```bash
cd backend
npm install
npm start
```

3. **Flutter App Setup**
```bash
cd flutter_app
flutter pub get
flutter run
```

4. **Admin Panel Setup**
```bash
cd admin_web
npm install
npm run dev
```

## API Endpoints

### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - User login
- `POST /api/auth/forgot-password` - Password reset
- `POST /api/auth/refresh` - Refresh token

### Servers
- `GET /api/servers` - List all servers
- `GET /api/servers/best` - Get best server (auto-select)
- `GET /api/servers/:id` - Get server by ID
- `POST /api/servers` - Create server (admin)
- `PUT /api/servers/:id` - Update server
- `DELETE /api/servers/:id` - Delete server
- `PATCH /api/servers/:id/status` - Toggle active status
- `PATCH /api/servers/:id/maintenance` - Set maintenance mode

### Users
- `GET /api/users` - List all users
- `GET /api/users/:id` - Get user by ID
- `PATCH /api/users/:id` - Update user
- `DELETE /api/users/:id` - Delete user
- `GET /api/users/:id/stats` - Get user statistics
- `GET /api/users/:id/history` - Get connection history

### Profiles
- `GET /api/profiles` - Get user profiles
- `POST /api/profiles` - Create profile
- `PUT /api/profiles/:id` - Update profile
- `DELETE /api/profiles/:id` - Delete profile
- `POST /api/profiles/:id/duplicate` - Duplicate profile
- `POST /api/profiles/import` - Import profile

### Notifications
- `GET /api/notifications` - Get user notifications
- `GET /api/notifications/unread` - Get unread count
- `PATCH /api/notifications/:id/read` - Mark as read
- `POST /api/notifications/read-all` - Mark all as read
- `DELETE /api/notifications/:id` - Delete notification

### Stats
- `GET /api/stats/global` - Get global statistics
- `GET /api/stats/user` - Get user statistics
- `GET /api/stats/server/:id` - Get server statistics

## Database Schema

### Tables

#### users
| Column | Type | Description |
|--------|------|-------------|
| id | uuid | Primary key (references auth.users) |
| email | text | User email |
| display_name | text | Display name |
| subscription_tier | text | Subscription level (free/premium) |
| is_active | boolean | Account status |
| created_at | timestamptz | Creation timestamp |

#### vpn_servers
| Column | Type | Description |
|--------|------|-------------|
| id | uuid | Primary key |
| name | text | Server name |
| hostname | text | Server hostname |
| ip_address | text | IP address |
| port | integer | Port number |
| country | text | Country name |
| city | text | City name |
| country_code | text | Two-letter country code |
| server_type | text | wireguard/openvpn |
| load | integer | Server load (0-100) |
| is_active | boolean | Active status |
| is_premium | boolean | Premium server flag |
| is_maintenance | boolean | Maintenance mode |

#### vpn_profiles
| Column | Type | Description |
|--------|------|-------------|
| id | uuid | Primary key |
| user_id | uuid | Owner user ID |
| name | text | Profile name |
| server_id | uuid | Associated server |
| protocol | text | VPN protocol |
| config_data | jsonb | Encrypted configuration |
| is_favorite | boolean | Favorite flag |

#### connection_history
| Column | Type | Description |
|--------|------|-------------|
| id | uuid | Primary key |
| user_id | uuid | User ID |
| server_id | uuid | Server ID |
| connected_at | timestamptz | Connection time |
| disconnected_at | timestamptz | Disconnection time |
| duration_seconds | integer | Connection duration |
| bytes_uploaded | bigint | Upload bytes |
| bytes_downloaded | bigint | Download bytes |

## Security Features

- JWT token authentication
- Supabase Row Level Security (RLS)
- Secure token storage (Flutter Secure Storage)
- CORS protection
- Helmet.js security headers
- Kill Switch architecture (client)
- DNS leak protection architecture
- Encrypted profile storage

## .monvpn Profile Format

```json
{
  "version": "1.0",
  "type": "monvpn",
  "profile": {
    "name": "Profile Name",
    "protocol": "wireguard",
    "config": {
      "private_key": "...",
      "address": "...",
      "dns": "..."
    }
  },
  "exported_at": "2024-01-01T00:00:00Z"
}
```

## License

MIT License - See LICENSE file for details
