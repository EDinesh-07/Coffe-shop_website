<?php
// Products API for Coffee Shop
// This file handles product-related operations via AJAX

require_once 'config.php';

$method = $_SERVER['REQUEST_METHOD'];
$action = $_GET['action'] ?? '';

// Route based on action
switch ($action) {
    case 'list':
        handleGetProducts();
        break;
    case 'featured':
        handleGetFeaturedProducts();
        break;
    case 'category':
        handleGetProductsByCategory();
        break;
    case 'details':
        handleGetProductDetails();
        break;
    case 'add':
        handleAddProduct();
        break;
    case 'update':
        handleUpdateProduct();
        break;
    case 'delete':
        handleDeleteProduct();
        break;
    case 'toggle_featured':
        handleToggleFeatured();
        break;
    case 'update_stock':
        handleUpdateStock();
        break;
    case 'categories':
        handleGetCategories();
        break;
    default:
        jsonResponse(['error' => 'Invalid action'], 400);
}

function handleGetProducts() {
    try {
        $pdo = getDBConnection();
        
        // Filter parameters
        $category = $_GET['category'] ?? '';
        $featured = $_GET['featured'] ?? '';
        $search = $_GET['search'] ?? '';
        $limit = (int)($_GET['limit'] ?? 50);
        $offset = (int)($_GET['offset'] ?? 0);
        
        $sql = 'SELECT * FROM products WHERE active = 1';
        $params = [];
        
        if (!empty($category) && $category !== 'all') {
            $sql .= ' AND category = ?';
            $params[] = $category;
        }
        
        if ($featured === 'true') {
            $sql .= ' AND featured = 1';
        }
        
        if (!empty($search)) {
            $sql .= ' AND (name LIKE ? OR description LIKE ?)';
            $params[] = '%' . $search . '%';
            $params[] = '%' . $search . '%';
        }
        
        $sql .= ' ORDER BY featured DESC, name ASC LIMIT ? OFFSET ?';
        $params[] = $limit;
        $params[] = $offset;
        
        $stmt = $pdo->prepare($sql);
        $stmt->execute($params);
        $products = $stmt->fetchAll();
        
        // Get total count for pagination
        $countSql = 'SELECT COUNT(*) FROM products WHERE active = 1';
        $countParams = [];
        
        if (!empty($category) && $category !== 'all') {
            $countSql .= ' AND category = ?';
            $countParams[] = $category;
        }
        
        if ($featured === 'true') {
            $countSql .= ' AND featured = 1';
        }
        
        if (!empty($search)) {
            $countSql .= ' AND (name LIKE ? OR description LIKE ?)';
            $countParams[] = '%' . $search . '%';
            $countParams[] = '%' . $search . '%';
        }
        
        $countStmt = $pdo->prepare($countSql);
        $countStmt->execute($countParams);
        $totalCount = $countStmt->fetchColumn();
        
        jsonResponse([
            'success' => true,
            'products' => $products,
            'total_count' => $totalCount,
            'limit' => $limit,
            'offset' => $offset
        ]);
        
    } catch (Exception $e) {
        error_log('Error getting products: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to retrieve products'], 500);
    }
}

function handleGetFeaturedProducts() {
    try {
        $pdo = getDBConnection();
        
        $stmt = $pdo->prepare('SELECT * FROM products WHERE active = 1 AND featured = 1 ORDER BY name ASC');
        $stmt->execute();
        $products = $stmt->fetchAll();
        
        jsonResponse([
            'success' => true,
            'products' => $products
        ]);
        
    } catch (Exception $e) {
        error_log('Error getting featured products: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to retrieve featured products'], 500);
    }
}

function handleGetProductsByCategory() {
    $category = $_GET['category'] ?? '';
    
    if (empty($category)) {
        jsonResponse(['error' => 'Category is required'], 400);
    }
    
    try {
        $pdo = getDBConnection();
        
        $stmt = $pdo->prepare('SELECT * FROM products WHERE active = 1 AND category = ? ORDER BY featured DESC, name ASC');
        $stmt->execute([$category]);
        $products = $stmt->fetchAll();
        
        jsonResponse([
            'success' => true,
            'category' => $category,
            'products' => $products
        ]);
        
    } catch (Exception $e) {
        error_log('Error getting products by category: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to retrieve products'], 500);
    }
}

function handleGetProductDetails() {
    $productId = (int)($_GET['id'] ?? 0);
    
    if ($productId <= 0) {
        jsonResponse(['error' => 'Valid product ID is required'], 400);
    }
    
    try {
        $pdo = getDBConnection();
        
        $stmt = $pdo->prepare('SELECT * FROM products WHERE id = ? AND active = 1');
        $stmt->execute([$productId]);
        $product = $stmt->fetch();
        
        if (!$product) {
            jsonResponse(['error' => 'Product not found'], 404);
        }
        
        jsonResponse([
            'success' => true,
            'product' => $product
        ]);
        
    } catch (Exception $e) {
        error_log('Error getting product details: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to retrieve product details'], 500);
    }
}

function handleAddProduct() {
    requireAdmin();
    
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) {
        $input = $_POST;
    }
    
    // Validate required fields
    $required = ['name', 'description', 'price', 'category'];
    foreach ($required as $field) {
        if (empty($input[$field])) {
            jsonResponse(['error' => ucfirst($field) . ' is required'], 400);
        }
    }
    
    // Validate price
    if (!is_numeric($input['price']) || $input['price'] < 0) {
        jsonResponse(['error' => 'Price must be a valid positive number'], 400);
    }
    
    // Validate category
    $validCategories = ['espresso', 'americano', 'latte', 'cappuccino', 'macchiato', 'mocha', 'cold_brew', 'frappuccino', 'tea', 'pastries'];
    if (!in_array($input['category'], $validCategories)) {
        jsonResponse(['error' => 'Invalid category'], 400);
    }
    
    try {
        $pdo = getDBConnection();
        
        $sql = 'INSERT INTO products (name, description, price, category, image_url, stock, featured, temperature, active, created_at) 
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1, NOW())';
        
        $params = [
            $input['name'],
            $input['description'],
            $input['price'],
            $input['category'],
            $input['image_url'] ?? null,
            (int)($input['stock'] ?? 0),
            (bool)($input['featured'] ?? false),
            $input['temperature'] ?? 'hot'
        ];
        
        $stmt = $pdo->prepare($sql);
        $stmt->execute($params);
        
        $productId = $pdo->lastInsertId();
        
        jsonResponse([
            'success' => true,
            'message' => 'Product added successfully',
            'product_id' => $productId
        ]);
        
    } catch (Exception $e) {
        error_log('Error adding product: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to add product'], 500);
    }
}

function handleUpdateProduct() {
    requireAdmin();
    
    $productId = (int)($_GET['id'] ?? 0);
    if ($productId <= 0) {
        jsonResponse(['error' => 'Valid product ID is required'], 400);
    }
    
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) {
        $input = $_POST;
    }
    
    try {
        $pdo = getDBConnection();
        
        // Check if product exists
        $checkStmt = $pdo->prepare('SELECT id FROM products WHERE id = ? AND active = 1');
        $checkStmt->execute([$productId]);
        if (!$checkStmt->fetch()) {
            jsonResponse(['error' => 'Product not found'], 404);
        }
        
        $updateFields = [];
        $params = [];
        
        // Build dynamic update query based on provided fields
        if (isset($input['name'])) {
            $updateFields[] = 'name = ?';
            $params[] = $input['name'];
        }
        
        if (isset($input['description'])) {
            $updateFields[] = 'description = ?';
            $params[] = $input['description'];
        }
        
        if (isset($input['price'])) {
            if (!is_numeric($input['price']) || $input['price'] < 0) {
                jsonResponse(['error' => 'Price must be a valid positive number'], 400);
            }
            $updateFields[] = 'price = ?';
            $params[] = $input['price'];
        }
        
        if (isset($input['category'])) {
            $validCategories = ['espresso', 'americano', 'latte', 'cappuccino', 'macchiato', 'mocha', 'cold_brew', 'frappuccino', 'tea', 'pastries'];
            if (!in_array($input['category'], $validCategories)) {
                jsonResponse(['error' => 'Invalid category'], 400);
            }
            $updateFields[] = 'category = ?';
            $params[] = $input['category'];
        }
        
        if (isset($input['image_url'])) {
            $updateFields[] = 'image_url = ?';
            $params[] = $input['image_url'];
        }
        
        if (isset($input['stock'])) {
            $updateFields[] = 'stock = ?';
            $params[] = (int)$input['stock'];
        }
        
        if (isset($input['featured'])) {
            $updateFields[] = 'featured = ?';
            $params[] = (bool)$input['featured'];
        }
        
        if (isset($input['temperature'])) {
            $updateFields[] = 'temperature = ?';
            $params[] = $input['temperature'];
        }
        
        if (empty($updateFields)) {
            jsonResponse(['error' => 'No fields to update'], 400);
        }
        
        $updateFields[] = 'updated_at = NOW()';
        $params[] = $productId;
        
        $sql = 'UPDATE products SET ' . implode(', ', $updateFields) . ' WHERE id = ?';
        $stmt = $pdo->prepare($sql);
        $stmt->execute($params);
        
        jsonResponse([
            'success' => true,
            'message' => 'Product updated successfully',
            'product_id' => $productId
        ]);
        
    } catch (Exception $e) {
        error_log('Error updating product: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to update product'], 500);
    }
}

function handleDeleteProduct() {
    requireAdmin();
    
    $productId = (int)($_GET['id'] ?? 0);
    if ($productId <= 0) {
        jsonResponse(['error' => 'Valid product ID is required'], 400);
    }
    
    try {
        $pdo = getDBConnection();
        
        // Soft delete - set active to 0
        $stmt = $pdo->prepare('UPDATE products SET active = 0, updated_at = NOW() WHERE id = ?');
        $stmt->execute([$productId]);
        
        if ($stmt->rowCount() === 0) {
            jsonResponse(['error' => 'Product not found'], 404);
        }
        
        jsonResponse([
            'success' => true,
            'message' => 'Product deleted successfully',
            'product_id' => $productId
        ]);
        
    } catch (Exception $e) {
        error_log('Error deleting product: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to delete product'], 500);
    }
}

function handleToggleFeatured() {
    requireAdmin();
    
    $productId = (int)($_GET['id'] ?? 0);
    if ($productId <= 0) {
        jsonResponse(['error' => 'Valid product ID is required'], 400);
    }
    
    try {
        $pdo = getDBConnection();
        
        // Toggle featured status
        $stmt = $pdo->prepare('UPDATE products SET featured = NOT featured, updated_at = NOW() WHERE id = ? AND active = 1');
        $stmt->execute([$productId]);
        
        if ($stmt->rowCount() === 0) {
            jsonResponse(['error' => 'Product not found'], 404);
        }
        
        // Get new status
        $checkStmt = $pdo->prepare('SELECT featured FROM products WHERE id = ?');
        $checkStmt->execute([$productId]);
        $featured = $checkStmt->fetchColumn();
        
        jsonResponse([
            'success' => true,
            'message' => 'Product featured status updated',
            'product_id' => $productId,
            'featured' => (bool)$featured
        ]);
        
    } catch (Exception $e) {
        error_log('Error toggling featured status: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to update featured status'], 500);
    }
}

function handleUpdateStock() {
    requireAdmin();
    
    $productId = (int)($_GET['id'] ?? 0);
    if ($productId <= 0) {
        jsonResponse(['error' => 'Valid product ID is required'], 400);
    }
    
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) {
        $input = $_POST;
    }
    
    if (!isset($input['stock']) || !is_numeric($input['stock']) || $input['stock'] < 0) {
        jsonResponse(['error' => 'Valid stock quantity is required'], 400);
    }
    
    try {
        $pdo = getDBConnection();
        
        $stmt = $pdo->prepare('UPDATE products SET stock = ?, updated_at = NOW() WHERE id = ? AND active = 1');
        $stmt->execute([(int)$input['stock'], $productId]);
        
        if ($stmt->rowCount() === 0) {
            jsonResponse(['error' => 'Product not found'], 404);
        }
        
        jsonResponse([
            'success' => true,
            'message' => 'Stock updated successfully',
            'product_id' => $productId,
            'stock' => (int)$input['stock']
        ]);
        
    } catch (Exception $e) {
        error_log('Error updating stock: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to update stock'], 500);
    }
}

function handleGetCategories() {
    try {
        $pdo = getDBConnection();
        
        // Get categories from products table
        $stmt = $pdo->prepare('SELECT DISTINCT category FROM products WHERE active = 1 ORDER BY category');
        $stmt->execute();
        $categories = $stmt->fetchAll(PDO::FETCH_COLUMN);
        
        // Also get categories from categories table if it exists
        try {
            $categoryStmt = $pdo->prepare('SELECT * FROM categories WHERE active = 1 ORDER BY sort_order, name');
            $categoryStmt->execute();
            $categoryData = $categoryStmt->fetchAll();
        } catch (Exception $e) {
            $categoryData = [];
        }
        
        jsonResponse([
            'success' => true,
            'categories' => $categories,
            'category_data' => $categoryData
        ]);
        
    } catch (Exception $e) {
        error_log('Error getting categories: ' . $e->getMessage());
        jsonResponse(['error' => 'Failed to retrieve categories'], 500);
    }
}
?>