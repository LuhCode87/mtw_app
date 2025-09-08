# MTW Admin Panel & Mobile App Integration

## Overview
This project provides a complete web admin panel for managing a mobile union membership app. It includes user authentication, database management, and REST API endpoints for mobile app integration.

## Project Structure

### Web Admin Panel (`admin/`)
- **Dashboard** - Overview with statistics and charts
- **User Management** - Admin users CRUD operations
- **Member Management** - Members CRUD operations
- **Complaints Management** - Complaints tracking and management
- **Messages Management** - System messages and notifications
- **Authentication** - Secure login/logout system
- **REST API** - Full API endpoints for mobile app integration

### Mobile App Integration (`lib/screens/admin/data/`)
- **MembersDataScreen** - Display members from admin database
- **ComplaintsDataScreen** - Display complaints from admin database
- **API Integration** - Real-time data synchronization

## Features

### Web Admin Panel
- ✅ Responsive Bootstrap 5 design
- ✅ Secure authentication system
- ✅ CRUD operations for all modules
- ✅ Dashboard with statistics
- ✅ RESTful API endpoints
- ✅ Database setup automation
- ✅ Security features (CSRF, XSS protection)
- ✅ Audit logging

### Mobile App Features
- ✅ Real-time data retrieval from admin panel
- ✅ Member data display
- ✅ Complaints data display
- ✅ API integration ready
- ✅ Error handling and loading states

## Quick Start

### 1. Database Setup
```bash
# Navigate to admin folder
cd admin/

# Run setup script
php setup.php
```

### 2. Configure Database
Edit `admin/includes/config.php`:
```php
define('DB_HOST', 'localhost');
define('DB_NAME', 'your_database');
define('DB_USER', 'your_username');
define('DB_PASS', 'your_password');
```

### 3. Access Admin Panel
- URL: `https://yourdomain.com/admin/`
- Default login: admin / admin123

### 4. Mobile App Configuration
Update API endpoints in mobile app:
```dart
// In lib/screens/admin/data/members_screen.dart
final response = await http.get(
  Uri.parse('https://yourdomain.com/admin/api/v2/members'),
);
```

## API Endpoints

### Authentication
- `POST /admin/api/v2/auth/login` - Admin login
- `POST /admin/api/v2/auth/logout` - Admin logout

### Members
- `GET /admin/api/v2/members` - List all members
- `POST /admin/api/v2/members` - Create new member
- `PUT /admin/api/v2/members/{id}` - Update member
- `DELETE /admin/api/v2/members/{id}` - Delete member

### Complaints
- `GET /admin/api/v2/complaints` - List all complaints
- `POST /admin/api/v2/complaints` - Create new complaint
- `PUT /admin/api/v2/complaints/{id}` - Update complaint
- `DELETE /admin/api/v2/complaints/{id}` - Delete complaint

### Messages
- `GET /admin/api/v2/messages` - List all messages
- `POST /admin/api/v2/messages` - Create new message
- `PUT /admin/api/v2/messages/{id}` - Update message
- `DELETE /admin/api/v2/messages/{id}` - Delete message

## Deployment

### Requirements
- PHP 7.4+
- MySQL 5.7+ or MariaDB 10.2+
- SSL certificate (recommended)

### Steps
1. Upload `admin/` folder to web server
2. Create MySQL database
3. Run `admin/setup.php`
4. Configure database credentials
5. Access admin panel

## Security Features
- Password hashing with bcrypt
- CSRF protection
- SQL injection prevention
- XSS protection
- Session management
- Audit logging

## Mobile App Integration
The mobile app can now:
- Display real-time member data
- Display real-time complaints data
- Connect to admin panel API
- Handle loading states and errors

## Support
For issues or questions, please check:
- `DEPLOYMENT.md` for detailed deployment guide
- PHP error logs
- Browser developer console
- Database connection test

## Next Steps
1. Customize admin panel branding
2. Add additional modules as needed
3. Set up automated backups
4. Configure email notifications
5. Add user roles and permissions
