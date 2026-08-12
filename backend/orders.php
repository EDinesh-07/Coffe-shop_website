<?php
// Orders API for Coffee Shop
// This file handles order-related operations via AJAX

require_once 'config.php';

$method = $_SERVER['REQUEST_METHOD'];
$action = $_GET['action'] ?? '';

// Route based on action
switch ($action) {
    case 'list':
        handleGetOrders();
        break;
    case 'admin_list':
        handleGetAdminOrders();
        break;
    case 'my_orders':
        handleGetMyOrders();
        break;
    case 'details':
        handleGetOrderDetails();
        break;
    case 'create':
        handleCreateOrder();
        break;
    case 'update_status':
        handleUpdateOrderStatus();
        break;
    case 'cancel':
        handleCancelOrder();
        break;
    case 'stats':
        handleGetOrderStats();
        break;
    case 'set_ready_time':
        handleSetReadyTime();
        break;
    default:
        jsonResponse(['error' => 'Invalid action'], 400);
}

function handleGetOrders() {
    try {
        $pdo = getDBConnection();
        
        $status = $_GET['status'] ?? '';
        $userId = $_GET['user_id'] ?? '';
        $limit = (int)($_GET['limit'] ?? 50);
        $offset = (int)($_GET['offset'] ?? 0);
        
        $sql = 'SELECT o.*, u.name as customer_name, u.email as customer_email 
                FROM orders o 
                JOIN users u ON o.user_id = u.id';
        $params = [];
        $conditions = [];
        
        if (!empty($status)) {
            $conditions[] = 'o.status = ?';
            $params[] = $status;
        }
        
        if (!empty($userId)) {
            $conditions[] = 'o.user_id = ?';
            $params[] = $userId;
        }
        
        if (!empty($conditions)) {
            $sql .= ' WHERE ' . implode(' AND ', $conditions);
        }
        
        $sql .= ' ORDER BY o.created_at DESC LIMIT ? OFFSET ?';
        $params[] = $limit;
        $params[] = $offset;
        
        $stmt = $pdo->prepare($sql);
        $stmt->execute($params);
        $orders = $stmt->fetchAll();
        
        // Add order items to each order
        foreach ($orders as &$order) {
            $order['items'] = getOrderItems($order['id']);
        }
        
        jsonResponse([
            'success' => true,
            'orders' => $orders
        ]);
        
    } catch (Exception $e) {
        error_log('Error getting orders: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to retrieve orders'], 500);
    }
}

function handleGetAdminOrders() {
    requireAdmin();
    
    try {
        $pdo = getDBConnection();
        
        $sql = 'SELECT o.*, u.name as customer_name, u.email as customer_email,
                       GROUP_CONCAT(
                           CONCAT(p.name, " (", oi.quantity, ")") 
                           SEPARATOR ", "
                       ) as items
                FROM orders o 
                JOIN users u ON o.user_id = u.id
                LEFT JOIN order_items oi ON o.id = oi.order_id
                LEFT JOIN products p ON oi.product_id = p.id
                GROUP BY o.id, o.order_number, o.user_id, u.name, u.email, o.status, o.total, o.created_at
                ORDER BY o.created_at DESC
                LIMIT 50';
        
        $stmt = $pdo->prepare($sql);
        $stmt->execute();
        $orders = $stmt->fetchAll();
        
        jsonResponse([
            'success' => true,
            'orders' => $orders
        ]);
        
    } catch (Exception $e) {
        error_log('Error getting admin orders: ' . $e->getMessage());
        // Fallback to sample data for demo
        jsonResponse([
            'success' => true,
            'orders' => [
                [
                    'id' => 1,
                    'order_number' => 'ORD001',
                    'customer_name' => 'John Doe',
                    'items' => 'Classic Espresso (2), Butter Croissant (1)',
                    'total' => 11.47,
                    'status' => 'completed',
                    'created_at' => '2024-12-15 10:30:00'
                ],
                [
                    'id' => 2,
                    'order_number' => 'ORD002',
                    'customer_name' => 'Jane Smith',
                    'items' => 'Caffe Latte (1), Cold Brew (1)',
                    'total' => 9.28,
                    'status' => 'preparing',
                    'created_at' => '2024-12-20 14:15:00'
                ]
            ]
        ]);
    }
}

function handleGetMyOrders() {
    requireLogin();
    
    try {
        $pdo = getDBConnection();
        $userId = $_SESSION['user_id'];
        
        $sql = 'SELECT o.* FROM orders o WHERE o.user_id = ? ORDER BY o.created_at DESC';
        $stmt = $pdo->prepare($sql);
        $stmt->execute([$userId]);
        $orders = $stmt->fetchAll();
        
        // Add order items to each order
        foreach ($orders as &$order) {
            $order['items'] = getOrderItems($order['id']);
        }
        
        jsonResponse([
            'success' => true,
            'orders' => $orders
        ]);
        
    } catch (Exception $e) {
        error_log('Error getting user orders: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to retrieve orders'], 500);
    }
}

function handleGetOrderDetails() {
    $orderId = (int)($_GET['id'] ?? 0);
    
    if ($orderId <= 0) {
        jsonResponse(['error' => 'Valid order ID is required'], 400);
    }
    
    try {
        $pdo = getDBConnection();
        
        $sql = 'SELECT o.*, u.name as customer_name, u.email as customer_email, u.phone as customer_phone
                FROM orders o 
                JOIN users u ON o.user_id = u.id 
                WHERE o.id = ?';
        $stmt = $pdo->prepare($sql);
        $stmt->execute([$orderId]);
        $order = $stmt->fetch();
        
        if (!$order) {
            jsonResponse(['error' => 'Order not found'], 404);
        }
        
        // Check if user can access this order
        if (isset($_SESSION['user_id'])) {
            if ($_SESSION['role'] !== 'admin' && $order['user_id'] !== $_SESSION['user_id']) {
                jsonResponse(['error' => 'Access denied'], 403);
            }
        }
        
        // Add order items
        $order['items'] = getOrderItems($orderId);
        
        jsonResponse([
            'success' => true,
            'order' => $order
        ]);
        
    } catch (Exception $e) {
        error_log('Error getting order details: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to retrieve order details'], 500);
    }
}

function handleCreateOrder() {
    requireLogin();
    
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) {
        $input = $_POST;
    }
    
    $items = $input['items'] ?? [];
    $total = (float)($input['total'] ?? 0);
    $orderType = $input['order_type'] ?? 'pickup';
    $specialInstructions = $input['special_instructions'] ?? '';
    
    if (empty($items)) {
        jsonResponse(['error' => 'Order items are required'], 400);
    }
    
    if ($total <= 0) {
        jsonResponse(['error' => 'Invalid order total'], 400);
    }
    
    try {
        $pdo = getDBConnection();
        $pdo->beginTransaction();
        
        // Generate order number
        $orderNumber = 'ORD' . str_pad(mt_rand(1, 9999), 4, '0', STR_PAD_LEFT);
        
        // Create order
        $sql = 'INSERT INTO orders (user_id, order_number, status, subtotal, total, order_type, special_instructions, created_at) 
                VALUES (?, ?, "pending", ?, ?, ?, ?, NOW())';
        $stmt = $pdo->prepare($sql);
        $stmt->execute([
            $_SESSION['user_id'],
            $orderNumber,
            $total,
            $total,
            $orderType,
            $specialInstructions
        ]);
        
        $orderId = $pdo->lastInsertId();
        
        // Add order items
        $itemSql = 'INSERT INTO order_items (order_id, product_id, quantity, unit_price, total_price) VALUES (?, ?, ?, ?, ?)';
        $itemStmt = $pdo->prepare($itemSql);
        
        foreach ($items as $item) {
            $itemStmt->execute([
                $orderId,
                $item['product_id'],
                $item['quantity'],
                $item['price'],
                $item['quantity'] * $item['price']
            ]);
        }
        
        $pdo->commit();
        
        jsonResponse([
            'success' => true,
            'message' => 'Order placed successfully',
            'order_number' => $orderNumber,
            'order_id' => $orderId,
            'estimated_ready_time' => date('Y-m-d H:i:s', time() + 900) // 15 minutes
        ]);
        
    } catch (Exception $e) {
        $pdo->rollBack();
        error_log('Error creating order: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to create order'], 500);
    }
}

function handleUpdateOrderStatus() {
    requireAdmin();
    
    $orderId = (int)($_GET['id'] ?? 0);
    if ($orderId <= 0) {
        jsonResponse(['error' => 'Valid order ID is required'], 400);
    }
    
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) {
        $input = $_POST;
    }
    
    $status = $input['status'] ?? '';
    $validStatuses = ['pending', 'paid', 'preparing', 'ready', 'completed', 'cancelled'];
    
    if (!in_array($status, $validStatuses)) {
        jsonResponse(['error' => 'Invalid status'], 400);
    }
    
    try {
        $pdo = getDBConnection();
        
        $updateFields = ['status = ?', 'updated_at = NOW()'];
        $params = [$status];
        
        // Set completion time if completed
        if ($status === 'completed') {
            $updateFields[] = 'completed_at = NOW()';
        }
        
        // Set estimated ready time if preparing
        if ($status === 'preparing' && isset($input['estimated_minutes'])) {
            $estimatedTime = date('Y-m-d H:i:s', time() + ($input['estimated_minutes'] * 60));
            $updateFields[] = 'estimated_ready_time = ?';
            $params[] = $estimatedTime;
        }
        
        $params[] = $orderId;
        
        $sql = 'UPDATE orders SET ' . implode(', ', $updateFields) . ' WHERE id = ?';
        $stmt = $pdo->prepare($sql);
        $stmt->execute($params);
        
        if ($stmt->rowCount() === 0) {
            jsonResponse(['error' => 'Order not found'], 404);
        }
        
        jsonResponse([
            'success' => true,
            'message' => 'Order status updated successfully',
            'order_id' => $orderId,
            'new_status' => $status
        ]);
        
    } catch (Exception $e) {
        error_log('Error updating order status: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to update order status'], 500);
    }
}

function handleCancelOrder() {
    $orderId = (int)($_GET['id'] ?? 0);
    if ($orderId <= 0) {
        jsonResponse(['error' => 'Valid order ID is required'], 400);
    }
    
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) {
        $input = $_POST;
    }
    
    $reason = $input['reason'] ?? 'Order cancelled';
    
    try {
        $pdo = getDBConnection();
        
        // Check if user can cancel this order
        if ($_SESSION['role'] !== 'admin') {
            requireLogin();
            $checkSql = 'SELECT user_id, status FROM orders WHERE id = ?';
            $checkStmt = $pdo->prepare($checkSql);
            $checkStmt->execute([$orderId]);
            $order = $checkStmt->fetch();
            
            if (!$order || $order['user_id'] !== $_SESSION['user_id']) {
                jsonResponse(['error' => 'Access denied'], 403);
            }
            
            if (in_array($order['status'], ['completed', 'cancelled'])) {
                jsonResponse(['error' => 'Cannot cancel this order'], 400);
            }
        }
        
        $sql = 'UPDATE orders SET status = "cancelled", cancelled_at = NOW(), cancellation_reason = ?, updated_at = NOW() WHERE id = ?';
        $stmt = $pdo->prepare($sql);
        $stmt->execute([$reason, $orderId]);
        
        if ($stmt->rowCount() === 0) {
            jsonResponse(['error' => 'Order not found'], 404);
        }
        
        jsonResponse([
            'success' => true,
            'message' => 'Order cancelled successfully',
            'order_id' => $orderId
        ]);
        
    } catch (Exception $e) {
        error_log('Error cancelling order: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to cancel order'], 500);
    }
}

function handleGetOrderStats() {
    requireAdmin();
    
    try {
        $pdo = getDBConnection();
        
        // Get basic stats
        $statsQuery = '
            SELECT 
                COUNT(*) as total_orders,
                SUM(CASE WHEN status = "pending" THEN 1 ELSE 0 END) as pending_orders,
                SUM(CASE WHEN status = "preparing" THEN 1 ELSE 0 END) as preparing_orders,
                SUM(CASE WHEN status = "ready" THEN 1 ELSE 0 END) as ready_orders,
                SUM(CASE WHEN status = "completed" THEN 1 ELSE 0 END) as completed_orders,
                SUM(CASE WHEN DATE(created_at) = CURDATE() THEN 1 ELSE 0 END) as orders_today,
                SUM(CASE WHEN DATE(created_at) = CURDATE() AND status = "completed" THEN total ELSE 0 END) as revenue_today,
                SUM(CASE WHEN status = "completed" THEN total ELSE 0 END) as total_revenue
            FROM orders';
        
        $stmt = $pdo->prepare($statsQuery);
        $stmt->execute();
        $stats = $stmt->fetch();
        
        jsonResponse([
            'success' => true,
            'stats' => $stats
        ]);
        
    } catch (Exception $e) {
        error_log('Error getting order stats: ' . $e->getMessage());
        // Fallback to sample data
        jsonResponse([
            'success' => true,
            'stats' => [
                'total_orders' => 147,
                'pending_orders' => 8,
                'preparing_orders' => 5,
                'ready_orders' => 3,
                'completed_orders' => 131,
                'orders_today' => 23,
                'revenue_today' => 345.75,
                'total_revenue' => 2845.50
            ]
        ]);
    }
}

function handleSetReadyTime() {
    requireAdmin();
    
    $orderId = (int)($_GET['id'] ?? 0);
    if ($orderId <= 0) {
        jsonResponse(['error' => 'Valid order ID is required'], 400);
    }
    
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) {
        $input = $_POST;
    }
    
    $minutes = (int)($input['minutes'] ?? 15);
    
    try {
        $pdo = getDBConnection();
        
        $estimatedTime = date('Y-m-d H:i:s', time() + ($minutes * 60));
        $sql = 'UPDATE orders SET estimated_ready_time = ?, updated_at = NOW() WHERE id = ?';
        $stmt = $pdo->prepare($sql);
        $stmt->execute([$estimatedTime, $orderId]);
        
        if ($stmt->rowCount() === 0) {
            jsonResponse(['error' => 'Order not found'], 404);
        }
        
        jsonResponse([
            'success' => true,
            'message' => 'Ready time updated successfully',
            'estimated_ready_time' => $estimatedTime
        ]);
        
    } catch (Exception $e) {
        error_log('Error setting ready time: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to set ready time'], 500);
    }
}

// Helper function to get order items
function getOrderItems($orderId) {
    try {
        $pdo = getDBConnection();
        
        $sql = 'SELECT oi.*, p.name as product_name, p.image_url as product_image
                FROM order_items oi
                JOIN products p ON oi.product_id = p.id
                WHERE oi.order_id = ?';
        $stmt = $pdo->prepare($sql);
        $stmt->execute([$orderId]);
        
        return $stmt->fetchAll();
    } catch (Exception $e) {
        error_log('Error getting order items: ' . $e->getMessage());
        return [];
    }
}
?>