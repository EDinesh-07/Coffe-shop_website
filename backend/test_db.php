<?php
// Database connectivity test
require_once 'config.php';

header('Content-Type: application/json');

try {
    // Test database connection
    $pdo = getDBConnection();
    
    // Test if database exists
    $stmt = $pdo->query("SELECT DATABASE() as current_db");
    $result = $stmt->fetch();
    
    // Test if users table exists
    $stmt = $pdo->query("SHOW TABLES LIKE 'users'");
    $usersTable = $stmt->fetch();
    
    // Test if we can query users table
    $userCount = 0;
    if ($usersTable) {
        $stmt = $pdo->query("SELECT COUNT(*) as count FROM users");
        $countResult = $stmt->fetch();
        $userCount = $countResult['count'];
    }
    
    echo json_encode([
        'success' => true,
        'message' => 'Database connection successful',
        'database' => $result['current_db'],
        'users_table_exists' => $usersTable ? true : false,
        'user_count' => $userCount,
        'timestamp' => date('Y-m-d H:i:s')
    ]);
    
} catch (Exception $e) {
    echo json_encode([
        'success' => false,
        'error' => $e->getMessage(),
        'suggestion' => 'Make sure XAMPP MySQL is running and coffee_shop database exists',
        'timestamp' => date('Y-m-d H:i:s')
    ]);
}
?>