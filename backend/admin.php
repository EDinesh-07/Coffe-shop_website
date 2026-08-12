<?php
// Admin API for Coffee Shop
// This file handles admin-specific operations via AJAX

require_once 'config.php';

// Require admin access for all operations
requireAdmin();

$action = $_GET['action'] ?? '';

// Route based on action
switch ($action) {
    case 'dashboard':
        handleDashboardData();
        break;
    case 'users':
        handleGetUsers();
        break;
    case 'user_details':
        handleGetUserDetails();
        break;
    case 'update_user':
        handleUpdateUser();
        break;
    case 'delete_user':
        handleDeleteUser();
        break;
    case 'system_stats':
        handleSystemStats();
        break;
    case 'activity_log':
        handleActivityLog();
        break;
    case 'promote_user':
        handlePromoteUser();
        break;
    case 'toggle_user_status':
        handleToggleUserStatus();
        break;
    case 'reset_user_password':
        handleResetUserPassword();
        break;
    default:
        jsonResponse(['error' => 'Invalid action'], 400);
}

function handleDashboardData() {
    // Sample dashboard data
    $dashboardData = [
        'stats' => [
            'total_orders' => 147,
            'total_revenue' => 2845.50,
            'total_products' => 28,
            'total_customers' => 89,
            'pending_orders' => 8,
            'completed_today' => 23,
            'revenue_today' => 345.75,
            'new_customers_today' => 3
        ],
        'recent_orders' => [
            [
                'id' => 5,
                'order_number' => 'ORD005',
                'customer_name' => 'David Brown',
                'items' => 'Cold Brew, Chai Latte, Banana Bread',
                'total' => 12.94,
                'status' => 'preparing',
                'created_at' => '2025-01-12 10:30:00'
            ],
            [
                'id' => 4,
                'order_number' => 'ORD004',
                'customer_name' => 'Sarah Wilson',
                'items' => 'Classic Mocha',
                'total' => 7.01,
                'status' => 'completed',
                'created_at' => '2025-01-12 09:15:00'
            ],
            [
                'id' => 3,
                'order_number' => 'ORD003',
                'customer_name' => 'Mike Johnson',
                'items' => 'Mocha, Frappuccino, Chocolate Croissant',
                'total' => 17.25,
                'status' => 'pending',
                'created_at' => '2025-01-12 08:45:00'
            ]
        ],
        'low_stock_products' => [
            ['name' => 'Croissant', 'stock' => 5, 'threshold' => 10],
            ['name' => 'Danish Pastry', 'stock' => 3, 'threshold' => 10],
            ['name' => 'Banana Bread', 'stock' => 2, 'threshold' => 5]
        ],
        'popular_products' => [
            ['name' => 'Classic Latte', 'orders' => 45, 'revenue' => 224.55],
            ['name' => 'Cappuccino', 'orders' => 38, 'revenue' => 170.62],
            ['name' => 'Cold Brew', 'orders' => 32, 'revenue' => 137.28]
        ],
        'sales_chart' => [
            ['date' => '2025-01-06', 'sales' => 125.50],
            ['date' => '2025-01-07', 'sales' => 189.75],
            ['date' => '2025-01-08', 'sales' => 156.25],
            ['date' => '2025-01-09', 'sales' => 203.40],
            ['date' => '2025-01-10', 'sales' => 178.90],
            ['date' => '2025-01-11', 'sales' => 234.15],
            ['date' => '2025-01-12', 'sales' => 345.75]
        ]
    ];
    
    jsonResponse([
        'success' => true,
        'dashboard' => $dashboardData
    ]);
}

function handleGetUsers() {
    $search = $_GET['search'] ?? '';
    $role = $_GET['role'] ?? '';
    $limit = (int)($_GET['limit'] ?? 50);
    $offset = (int)($_GET['offset'] ?? 0);
    
    try {
        $pdo = getDBConnection();
        
        $sql = 'SELECT u.id, u.name, u.email, u.role, u.active, u.phone, u.address, u.created_at, u.last_login,
                       COUNT(DISTINCT o.id) as orders_count,
                       COALESCE(SUM(o.total), 0) as total_spent
                FROM users u
                LEFT JOIN orders o ON u.id = o.user_id
                WHERE 1=1';
        $params = [];
        
        if (!empty($search)) {
            $sql .= ' AND (u.name LIKE ? OR u.email LIKE ?)';
            $params[] = '%' . $search . '%';
            $params[] = '%' . $search . '%';
        }
        
        if (!empty($role)) {
            $sql .= ' AND u.role = ?';
            $params[] = $role;
        }
        
        $sql .= ' GROUP BY u.id, u.name, u.email, u.role, u.active, u.phone, u.address, u.created_at, u.last_login
                  ORDER BY u.created_at DESC
                  LIMIT ? OFFSET ?';
        $params[] = $limit;
        $params[] = $offset;
        
        $stmt = $pdo->prepare($sql);
        $stmt->execute($params);
        $users = $stmt->fetchAll();
        
        // Get total count for pagination
        $countSql = 'SELECT COUNT(*) FROM users u WHERE 1=1';
        $countParams = [];
        
        if (!empty($search)) {
            $countSql .= ' AND (u.name LIKE ? OR u.email LIKE ?)';
            $countParams[] = '%' . $search . '%';
            $countParams[] = '%' . $search . '%';
        }
        
        if (!empty($role)) {
            $countSql .= ' AND u.role = ?';
            $countParams[] = $role;
        }
        
        $countStmt = $pdo->prepare($countSql);
        $countStmt->execute($countParams);
        $totalCount = $countStmt->fetchColumn();
        
        jsonResponse([
            'success' => true,
            'users' => $users,
            'total_count' => $totalCount,
            'limit' => $limit,
            'offset' => $offset
        ]);
        
    } catch (Exception $e) {
        error_log('Error getting users: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to retrieve users'], 500);
    }
}

function handleGetUserDetails() {
    $userId = (int)($_GET['id'] ?? 0);
    
    if ($userId <= 0) {
        jsonResponse(['error' => 'Valid user ID is required'], 400);
    }
    
    // Sample user details (would normally come from database)
    $userDetails = [
        'id' => $userId,
        'name' => 'John Doe',
        'email' => 'john.doe@example.com',
        'role' => 'customer',
        'active' => 1,
        'phone' => '+1 234 567 8900',
        'address' => '123 Main St, City, State 12345',
        'created_at' => '2024-11-15 10:30:00',
        'last_login' => '2024-12-20 14:22:00',
        'orders_count' => 12,
        'total_spent' => 156.89,
        'loyalty_points' => 250,
        'recent_orders' => [
            ['order_number' => 'ORD001', 'total' => 11.47, 'status' => 'completed', 'date' => '2024-12-15'],
            ['order_number' => 'ORD002', 'total' => 9.28, 'status' => 'preparing', 'date' => '2024-12-20']
        ]
    ];
    
    jsonResponse([
        'success' => true,
        'user' => $userDetails
    ]);
}

function handleUpdateUser() {
    $userId = (int)($_GET['id'] ?? 0);
    
    if ($userId <= 0) {
        jsonResponse(['error' => 'Valid user ID is required'], 400);
    }
    
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) {
        $input = $_POST;
    }
    
    try {
        $pdo = getDBConnection();
        
        // Check if user exists
        $checkStmt = $pdo->prepare('SELECT id FROM users WHERE id = ?');
        $checkStmt->execute([$userId]);
        if (!$checkStmt->fetch()) {
            jsonResponse(['error' => 'User not found'], 404);
        }
        
        $updateFields = [];
        $params = [];
        
        // Build dynamic update query based on provided fields
        if (isset($input['name'])) {
            $updateFields[] = 'name = ?';
            $params[] = $input['name'];
        }
        
        if (isset($input['email'])) {
            if (!filter_var($input['email'], FILTER_VALIDATE_EMAIL)) {
                jsonResponse(['error' => 'Invalid email format'], 400);
            }
            $updateFields[] = 'email = ?';
            $params[] = $input['email'];
        }
        
        if (isset($input['role'])) {
            if (!in_array($input['role'], ['customer', 'admin'])) {
                jsonResponse(['error' => 'Invalid role'], 400);
            }
            $updateFields[] = 'role = ?';
            $params[] = $input['role'];
        }
        
        if (isset($input['active'])) {
            $updateFields[] = 'active = ?';
            $params[] = (bool)$input['active'];
        }
        
        if (isset($input['phone'])) {
            $updateFields[] = 'phone = ?';
            $params[] = $input['phone'];
        }
        
        if (isset($input['address'])) {
            $updateFields[] = 'address = ?';
            $params[] = $input['address'];
        }
        
        if (empty($updateFields)) {
            jsonResponse(['error' => 'No fields to update'], 400);
        }
        
        $updateFields[] = 'updated_at = NOW()';
        $params[] = $userId;
        
        $sql = 'UPDATE users SET ' . implode(', ', $updateFields) . ' WHERE id = ?';
        $stmt = $pdo->prepare($sql);
        $stmt->execute($params);
        
        jsonResponse([
            'success' => true,
            'message' => 'User updated successfully',
            'user_id' => $userId
        ]);
        
    } catch (Exception $e) {
        error_log('Error updating user: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to update user'], 500);
    }
}

function handleDeleteUser() {
    $userId = (int)($_GET['id'] ?? 0);
    
    if ($userId <= 0) {
        jsonResponse(['error' => 'Valid user ID is required'], 400);
    }
    
    // Prevent admin from deleting themselves
    if ($userId === $_SESSION['user_id']) {
        jsonResponse(['error' => 'Cannot delete your own account'], 400);
    }
    
    try {
        $pdo = getDBConnection();
        
        // Soft delete - set active to 0 instead of actual deletion
        $stmt = $pdo->prepare('UPDATE users SET active = 0, updated_at = NOW() WHERE id = ?');
        $stmt->execute([$userId]);
        
        if ($stmt->rowCount() === 0) {
            jsonResponse(['error' => 'User not found'], 404);
        }
        
        jsonResponse([
            'success' => true,
            'message' => 'User deactivated successfully',
            'user_id' => $userId
        ]);
        
    } catch (Exception $e) {
        error_log('Error deactivating user: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to deactivate user'], 500);
    }
}

function handleSystemStats() {
    $period = $_GET['period'] ?? '7days'; // 7days, 30days, 3months, 1year
    
    $stats = [
        'orders' => [
            'total' => 147,
            'pending' => 8,
            'preparing' => 5,
            'completed' => 134,
            'cancelled' => 0
        ],
        'revenue' => [
            'total' => 2845.50,
            'today' => 345.75,
            'this_week' => 1234.80,
            'this_month' => 2845.50
        ],
        'products' => [
            'total' => 28,
            'active' => 28,
            'low_stock' => 3,
            'out_of_stock' => 0
        ],
        'customers' => [
            'total' => 89,
            'active' => 87,
            'new_this_month' => 12,
            'returning' => 77
        ],
        'performance' => [
            'avg_order_value' => 19.36,
            'avg_preparation_time' => 12, // minutes
            'customer_satisfaction' => 4.7, // out of 5
            'repeat_customer_rate' => 86.5 // percentage
        ]
    ];
    
    jsonResponse([
        'success' => true,
        'period' => $period,
        'stats' => $stats
    ]);
}

function handleActivityLog() {
    $limit = (int)($_GET['limit'] ?? 20);
    $offset = (int)($_GET['offset'] ?? 0);
    
    // Sample activity log
    $activities = [
        [
            'id' => 1,
            'admin_name' => 'Admin User',
            'action' => 'updated_order_status',
            'resource' => 'Order #ORD005',
            'details' => 'Changed status from pending to preparing',
            'timestamp' => '2025-01-12 10:35:00'
        ],
        [
            'id' => 2,
            'admin_name' => 'Admin User',
            'action' => 'added_product',
            'resource' => 'Holiday Spice Latte',
            'details' => 'Added new seasonal product',
            'timestamp' => '2025-01-11 15:20:00'
        ],
        [
            'id' => 3,
            'admin_name' => 'Admin User',
            'action' => 'updated_user',
            'resource' => 'User #3 (Jane Smith)',
            'details' => 'Updated user profile information',
            'timestamp' => '2025-01-11 14:15:00'
        ]
    ];
    
    $totalActivities = count($activities);
    $activities = array_slice($activities, $offset, $limit);
    
    jsonResponse([
        'success' => true,
        'activities' => array_values($activities),
        'total_count' => $totalActivities,
        'limit' => $limit,
        'offset' => $offset
    ]);
}

function handlePromoteUser() {
    $userId = (int)($_GET['id'] ?? 0);
    
    if ($userId <= 0) {
        jsonResponse(['error' => 'Valid user ID is required'], 400);
    }
    
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) {
        $input = $_POST;
    }
    
    $newRole = $input['role'] ?? '';
    
    if (!in_array($newRole, ['customer', 'admin'])) {
        jsonResponse(['error' => 'Invalid role. Must be "customer" or "admin"'], 400);
    }
    
    try {
        $pdo = getDBConnection();
        
        // Check if user exists
        $checkStmt = $pdo->prepare('SELECT id, role FROM users WHERE id = ?');
        $checkStmt->execute([$userId]);
        $user = $checkStmt->fetch();
        
        if (!$user) {
            jsonResponse(['error' => 'User not found'], 404);
        }
        
        // Update role
        $stmt = $pdo->prepare('UPDATE users SET role = ?, updated_at = NOW() WHERE id = ?');
        $stmt->execute([$newRole, $userId]);
        
        jsonResponse([
            'success' => true,
            'message' => 'User role updated successfully',
            'user_id' => $userId,
            'new_role' => $newRole
        ]);
        
    } catch (Exception $e) {
        error_log('Error promoting user: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to update user role'], 500);
    }
}

function handleToggleUserStatus() {
    $userId = (int)($_GET['id'] ?? 0);
    
    if ($userId <= 0) {
        jsonResponse(['error' => 'Valid user ID is required'], 400);
    }
    
    // Prevent admin from deactivating themselves
    if ($userId === $_SESSION['user_id']) {
        jsonResponse(['error' => 'Cannot modify your own account status'], 400);
    }
    
    try {
        $pdo = getDBConnection();
        
        // Toggle active status
        $stmt = $pdo->prepare('UPDATE users SET active = NOT active, updated_at = NOW() WHERE id = ?');
        $stmt->execute([$userId]);
        
        if ($stmt->rowCount() === 0) {
            jsonResponse(['error' => 'User not found'], 404);
        }
        
        // Get new status
        $checkStmt = $pdo->prepare('SELECT active FROM users WHERE id = ?');
        $checkStmt->execute([$userId]);
        $active = $checkStmt->fetchColumn();
        
        jsonResponse([
            'success' => true,
            'message' => 'User status updated successfully',
            'user_id' => $userId,
            'active' => (bool)$active
        ]);
        
    } catch (Exception $e) {
        error_log('Error toggling user status: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to update user status'], 500);
    }
}

function handleResetUserPassword() {
    $userId = (int)($_GET['id'] ?? 0);
    
    if ($userId <= 0) {
        jsonResponse(['error' => 'Valid user ID is required'], 400);
    }
    
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) {
        $input = $_POST;
    }
    
    $newPassword = $input['password'] ?? '';
    
    if (strlen($newPassword) < PASSWORD_MIN_LENGTH) {
        jsonResponse(['error' => 'Password must be at least ' . PASSWORD_MIN_LENGTH . ' characters'], 400);
    }
    
    try {
        $pdo = getDBConnection();
        
        // Check if user exists
        $checkStmt = $pdo->prepare('SELECT id FROM users WHERE id = ?');
        $checkStmt->execute([$userId]);
        if (!$checkStmt->fetch()) {
            jsonResponse(['error' => 'User not found'], 404);
        }
        
        // Hash and update password
        $hashedPassword = password_hash($newPassword, PASSWORD_DEFAULT);
        $stmt = $pdo->prepare('UPDATE users SET password_hash = ?, updated_at = NOW() WHERE id = ?');
        $stmt->execute([$hashedPassword, $userId]);
        
        jsonResponse([
            'success' => true,
            'message' => 'Password reset successfully',
            'user_id' => $userId
        ]);
        
    } catch (Exception $e) {
        error_log('Error resetting password: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to reset password'], 500);
    }
}
?>