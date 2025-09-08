# MTW Admin Panel Deployment Guide

## Overview
This guide will help you deploy the complete MTW Admin Panel to your web hosting environment.

## Prerequisites
- Web hosting with PHP 7.4+ support
- MySQL 5.7+ or MariaDB 10.2+
- SSL certificate (recommended for production)
- FTP access or file manager

## File Structure
```
admin/
├── index.php                 # Main dashboard
├── setup.php                 # Database setup script
├── auth/
│   └── login.php            # Admin login
├── includes/
│   ├── config.php           # Database configuration
│   ├── auth.php             # Authentication functions
│   ├── navbar.php           # Top navigation
│   └── sidebar.php          # Sidebar navigation
├── api/v2/
│   └── index.php            # REST API endpoints
├── modules/
│   ├── members/
│   │   ├── index.php        # List members
│   │   ├── add.php          # Add member
│   │   ├── edit.php         # Edit member
│   │   └── delete.php       # Delete member
│   ├── complaints/
│   │   ├── index.php        # List complaints
│   │   ├── add.php          # Add complaint
│   │   ├── edit.php         # Edit complaint
│   │   └── delete.php       # Delete complaint
│   └── messages/
│       ├── index.php        # List messages
│       ├── add.php          # Add message
│       ├── edit.php         # Edit message
│       └── delete.php       # Delete message
├── assets/
│   ├── css/
│   │   └── admin.css        # Admin styles
│   ├── js/
│   │   └── admin.js         # Admin scripts
│   └── images/
│       └── logo.png         # Logo image
```

## Deployment Steps

### 1. Upload Files
Upload the entire `admin/` folder to your web server's root directory or a subdirectory.

### 2. Database Setup
1. Create a MySQL database (e.g., `mtw_admin`)
2. Update database credentials in `admin/includes/config.php`:
   ```php
   define('DB_HOST', 'localhost');
   define('DB_NAME', 'your_database_name');
   define('DB_USER', 'your_database_user');
   define('DB_PASS', 'your_database_password');
   ```

3. Run the setup script:
   - Navigate to `https://yourdomain.com/admin/setup.php`
   - This will create all necessary tables and insert sample data

### 3. Configuration
Update the following in `admin/includes/config.php`:
```php
define('APP_URL', 'https://yourdomain.com/admin/');
define('API_BASE_URL', 'https://yourdomain.com/api/v2/');
```

### 4. Security Setup
1. Change the default admin password immediately after first login
2. Set proper file permissions:
   - PHP files: 644
   - Folders: 755
   - Config files: 600 (after setup)

### 5. SSL Configuration
Ensure your hosting has SSL enabled. Update all URLs to use HTTPS.

## API Endpoints
The admin panel provides the following REST API endpoints:

### Authentication
- `POST /admin/api/v2/auth/login` - Admin login
- `POST /admin/api/v2/auth/logout` - Admin logout

### Members
- `GET /admin/api/v2/members` - List all members
- `GET /admin/api/v2/members/{id}` - Get member by ID
- `POST /admin/api/v2/members` - Create new member
- `PUT /admin/api/v2/members/{id}` - Update member
- `DELETE /admin/api/v2/members/{id}` - Delete member

### Complaints
- `GET /admin/api/v2/complaints` - List all complaints
- `GET /admin/api/v2/complaints/{id}` - Get complaint by ID
- `POST /admin/api/v2/complaints` - Create new complaint
- `PUT /admin/api/v2/complaints/{id}` - Update complaint
- `DELETE /admin/api/v2/complaints/{id}` - Delete complaint

### Messages
- `GET /admin/api/v2/messages` - List all messages
- `GET /admin/api/v2/messages/{id}` - Get message by ID
- `POST /admin/api/v2/messages` - Create new message
- `PUT /admin/api/v2/messages/{id}` - Update message
- `DELETE /admin/api/v2/messages/{id}` - Delete message

### Statistics
- `GET /admin/api/v2/dashboard` - Dashboard statistics
- `GET /admin/api/v2/stats` - Detailed statistics

## Default Login
After setup, use these credentials to login:
- **Username:** admin
- **Password:** admin123

## Mobile App Integration
The Flutter app can now connect to these endpoints to retrieve and manage data.

## Security Features
- Password hashing with bcrypt
- CSRF protection
- SQL injection prevention
- XSS protection
- Session management
- Audit logging

## Troubleshooting
1. **Database Connection Error**: Check credentials in config.php
2. **404 Errors**: Ensure .htaccess is properly configured
3. **Permission Errors**: Check file permissions (644 for files, 755 for directories)
4. **SSL Issues**: Ensure SSL certificate is properly installed

## Support
For issues or questions, please check:
1. PHP error logs
2. Browser developer console
3. Database connection test
4. File permissions

## Next Steps
1. Customize the admin panel branding
2. Add additional modules as needed
3. Set up automated backups
4. Configure email notifications
5. Add user roles and permissions
