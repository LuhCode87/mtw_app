<?php
// Enhanced setup script for MTW Admin Panel
header("Content-Type: application/json");

// Database configuration
$host = 'localhost';
$username = 'root';
$password = '';

try {
    // Connect to MySQL server
    $pdo = new PDO("mysql:host=$host;charset=utf8", $username, $password);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    
    // Create database if it doesn't exist
    $pdo->exec("CREATE DATABASE IF NOT EXISTS mtw_admin");
    $pdo->exec("USE mtw_admin");
    
    // Create tables with enhanced structure
    $tables = [
        "admins" => "CREATE TABLE IF NOT EXISTS admins (
            id INT AUTO_INCREMENT PRIMARY KEY,
            username VARCHAR(50) NOT NULL UNIQUE,
            password VARCHAR(255) NOT NULL,
            email VARCHAR(100) NOT NULL UNIQUE,
            role ENUM('super_admin', 'admin', 'moderator') DEFAULT 'admin',
            last_login TIMESTAMP NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        )",
        
        "members" => "CREATE TABLE IF NOT EXISTS members (
            id INT AUTO_INCREMENT PRIMARY KEY,
            name VARCHAR(100) NOT NULL,
            email VARCHAR(100) NOT NULL UNIQUE,
            phone VARCHAR(20),
            address TEXT,
            membership_number VARCHAR(50) UNIQUE,
            status ENUM('active', 'inactive', 'pending', 'suspended') DEFAULT 'active',
            joined_date DATE,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        )",
        
        "complaints" => "CREATE TABLE IF NOT EXISTS complaints (
            id INT AUTO_INCREMENT PRIMARY KEY,
            title VARCHAR(255) NOT NULL,
            description TEXT,
            status ENUM('pending', 'in_progress', 'resolved', 'closed', 'rejected') DEFAULT 'pending',
            priority ENUM('low', 'medium', 'high', 'urgent') DEFAULT 'medium',
            category ENUM('general', 'technical', 'billing', 'service', 'safety') DEFAULT 'general',
            member_id INT,
            assigned_to INT,
            resolution_notes TEXT,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            FOREIGN KEY (member_id) REFERENCES members(id) ON DELETE SET NULL,
            FOREIGN KEY (assigned_to) REFERENCES admins(id) ON DELETE SET NULL
        )",
        
        "messages" => "CREATE TABLE IF NOT EXISTS messages (
            id INT AUTO_INCREMENT PRIMARY KEY,
            subject VARCHAR(255) NOT NULL,
            content TEXT NOT NULL,
            type ENUM('notification', 'alert', 'message', 'announcement') DEFAULT 'message',
            status ENUM('unread', 'read', 'archived', 'deleted') DEFAULT 'unread',
            sender_id INT,
            recipient_id INT,
            priority ENUM('low', 'medium', 'high') DEFAULT 'medium',
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            FOREIGN KEY (sender_id) REFERENCES admins(id) ON DELETE SET NULL,
            FOREIGN KEY (recipient_id) REFERENCES members(id) ON DELETE SET NULL
        )",
        
        "audit_logs" => "CREATE TABLE IF NOT EXISTS audit_logs (
            id INT AUTO_INCREMENT PRIMARY KEY,
            admin_id INT,
            action VARCHAR(100) NOT NULL,
            table_name VARCHAR(50),
            record_id INT,
            old_values JSON,
            new_values JSON,
            ip_address VARCHAR(45),
            user_agent TEXT,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (admin_id) REFERENCES admins(id) ON DELETE SET NULL
        )"
    ];
    
    foreach ($tables as $tableName => $sql) {
        $pdo->exec($sql);
    }
    
    // Create indexes for better performance
    $indexes = [
        "CREATE INDEX idx_members_status ON members(status)",
        "CREATE INDEX idx_members_email ON members(email)",
        "CREATE INDEX idx_complaints_status ON complaints(status)",
        "CREATE INDEX idx_complaints_priority ON complaints(priority)",
        "CREATE INDEX idx_complaints_category ON complaints(category)",
        "CREATE INDEX idx_messages_status ON messages(status)",
        "CREATE INDEX idx_messages_type ON messages(type)",
        "CREATE INDEX idx_audit_logs_admin ON audit_logs(admin_id)",
        "CREATE INDEX idx_audit_logs_created ON audit_logs(created_at)"
    ];
    
    foreach ($indexes as $index) {
        $pdo->exec($index);
    }
    
    // Insert default admin with hashed password
    $defaultPassword = password_hash('admin123', PASSWORD_DEFAULT);
    $pdo->exec("INSERT IGNORE INTO admins (username, password, email, role) VALUES 
        ('admin', '$defaultPassword', 'admin@mtw.local', 'super_admin')");
    
    // Insert sample data
    $pdo->exec("INSERT IGNORE INTO members (name, email, phone, membership_number, status, joined_date) VALUES 
        ('John Doe', 'john@example.com', '1234567890', 'MTW001', 'active', '2024-01-15'),
        ('Jane Smith', 'jane@example.com', '0987654321', 'MTW002', 'active', '2024-02-20'),
        ('Bob Johnson', 'bob@example.com', '5551234567', 'MTW003', 'inactive', '2023-12-10')");
    
    $pdo->exec("INSERT IGNORE INTO complaints (title, description, status, priority, category, member_id) VALUES 
        ('Website Login Issue', 'Cannot login to the member portal', 'pending', 'high', 'technical', 1),
        ('Payment Processing', 'Payment not reflecting in account', 'in_progress', 'medium', 'billing', 2),
        ('Service Request', 'Need help with membership renewal', 'resolved', 'low', 'service', 3)");
    
    $pdo->exec("INSERT IGNORE INTO messages (subject, content, type, status, priority) VALUES 
        ('Welcome to MTW', 'Welcome to the MTW Admin Panel', 'notification', 'unread', 'medium'),
        ('System Maintenance', 'Scheduled maintenance on Sunday 2-4 AM', 'alert', 'unread', 'high')");
    
    echo json_encode([
        'success' => true,
        'message' => 'MTW Admin Panel setup completed successfully',
        'database' => 'mtw_admin',
        'tables_created' => array_keys($tables),
        'indexes_created' => count($indexes),
        'default_admin' => [
            'username' => 'admin',
            'password' => 'admin123',
            'email' => 'admin@mtw.local'
        ],
        'sample_data' => 'Inserted',
        'next_steps' => [
            '1. Upload the admin folder to your web server',
            '2. Ensure the database credentials are correct in admin/includes/config.php',
            '3. Access the admin panel at https://yourdomain.com/admin/',
            '4. Login with username: admin, password: admin123',
            '5. Change the default admin password immediately'
        ]
    ]);
    
} catch(PDOException $e) {
    echo json_encode([
        'success' => false,
        'message' => 'Setup failed: ' . $e->getMessage(),
        'error_code' => $e->getCode()
    ]);
}
?>
