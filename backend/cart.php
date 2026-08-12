<?php
// Cart API for Coffee Shop
// This file handles shopping cart operations via AJAX

require_once 'config.php';

// Cart data is stored in session
if (!isset($_SESSION['cart'])) {
    $_SESSION['cart'] = [];
}

$action = $_GET['action'] ?? '';

// Route based on action
switch ($action) {
    case 'get':
        handleGetCart();
        break;
    case 'add':
        handleAddToCart();
        break;
    case 'update':
        handleUpdateCart();
        break;
    case 'remove':
        handleRemoveFromCart();
        break;
    case 'clear':
        handleClearCart();
        break;
    case 'count':
        handleGetCartCount();
        break;
    default:
        jsonResponse(['error' => 'Invalid action'], 400);
}

function handleGetCart() {
    $cart = $_SESSION['cart'];
    $cartTotal = 0;
    $cartItems = [];
    
    // Sample products for cart calculation (would normally come from database)
    $products = [
        1 => ['name' => 'Classic Latte', 'price' => 4.99, 'image' => 'latte.jpg'],
        2 => ['name' => 'Cappuccino', 'price' => 4.49, 'image' => 'cappuccino.jpg'],
        3 => ['name' => 'Espresso', 'price' => 2.99, 'image' => 'espresso.jpg'],
        4 => ['name' => 'Cold Brew', 'price' => 4.29, 'image' => 'cold-brew.jpg'],
        5 => ['name' => 'Mocha', 'price' => 5.49, 'image' => 'mocha.jpg'],
        6 => ['name' => 'Americano', 'price' => 3.99, 'image' => 'americano.jpg'],
        7 => ['name' => 'Frappuccino', 'price' => 5.99, 'image' => 'frappuccino.jpg'],
        8 => ['name' => 'Chai Latte', 'price' => 4.79, 'image' => 'chai-latte.jpg'],
        9 => ['name' => 'Croissant', 'price' => 2.99, 'image' => 'croissant.jpg'],
        10 => ['name' => 'Danish Pastry', 'price' => 3.49, 'image' => 'danish.jpg'],
        11 => ['name' => 'Muffin', 'price' => 2.79, 'image' => 'muffin.jpg'],
        12 => ['name' => 'Banana Bread', 'price' => 3.25, 'image' => 'banana-bread.jpg']
    ];
    
    foreach ($cart as $productId => $item) {
        if (isset($products[$productId])) {
            $product = $products[$productId];
            $itemTotal = $product['price'] * $item['quantity'];
            $cartTotal += $itemTotal;
            
            $cartItems[] = [
                'product_id' => $productId,
                'name' => $product['name'],
                'price' => $product['price'],
                'image' => $product['image'],
                'quantity' => $item['quantity'],
                'size' => $item['size'] ?? 'medium',
                'customizations' => $item['customizations'] ?? [],
                'item_total' => round($itemTotal, 2)
            ];
        }
    }
    
    jsonResponse([
        'success' => true,
        'cart' => [
            'items' => $cartItems,
            'total_items' => array_sum(array_column($cart, 'quantity')),
            'subtotal' => round($cartTotal, 2),
            'tax' => round($cartTotal * 0.08, 2), // 8% tax
            'total' => round($cartTotal * 1.08, 2)
        ]
    ]);
}

function handleAddToCart() {
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) {
        $input = $_POST;
    }
    
    $productId = (int)($input['product_id'] ?? 0);
    $quantity = (int)($input['quantity'] ?? 1);
    $size = $input['size'] ?? 'medium';
    $customizations = $input['customizations'] ?? [];
    
    if ($productId <= 0 || $quantity <= 0) {
        jsonResponse(['error' => 'Invalid product ID or quantity'], 400);
    }
    
    if ($quantity > 10) {
        jsonResponse(['error' => 'Maximum quantity per item is 10'], 400);
    }
    
    // Add or update item in cart
    if (isset($_SESSION['cart'][$productId])) {
        $_SESSION['cart'][$productId]['quantity'] += $quantity;
        
        // Ensure we don't exceed maximum quantity
        if ($_SESSION['cart'][$productId]['quantity'] > 10) {
            $_SESSION['cart'][$productId]['quantity'] = 10;
        }
    } else {
        $_SESSION['cart'][$productId] = [
            'quantity' => $quantity,
            'size' => $size,
            'customizations' => $customizations,
            'added_at' => time()
        ];
    }
    
    $totalItems = array_sum(array_column($_SESSION['cart'], 'quantity'));
    
    jsonResponse([
        'success' => true,
        'message' => 'Item added to cart',
        'cart_count' => $totalItems
    ]);
}

function handleUpdateCart() {
    $input = json_decode(file_get_contents('php://input'), true);
    if (!$input) {
        $input = $_POST;
    }
    
    $productId = (int)($input['product_id'] ?? 0);
    $quantity = (int)($input['quantity'] ?? 1);
    
    if ($productId <= 0) {
        jsonResponse(['error' => 'Invalid product ID'], 400);
    }
    
    if (!isset($_SESSION['cart'][$productId])) {
        jsonResponse(['error' => 'Item not found in cart'], 404);
    }
    
    if ($quantity <= 0) {
        // Remove item if quantity is 0 or negative
        unset($_SESSION['cart'][$productId]);
        $message = 'Item removed from cart';
    } else {
        if ($quantity > 10) {
            $quantity = 10;
        }
        
        $_SESSION['cart'][$productId]['quantity'] = $quantity;
        $message = 'Cart item updated';
    }
    
    $totalItems = array_sum(array_column($_SESSION['cart'], 'quantity'));
    
    jsonResponse([
        'success' => true,
        'message' => $message,
        'cart_count' => $totalItems
    ]);
}

function handleRemoveFromCart() {
    $productId = (int)($_GET['product_id'] ?? $_POST['product_id'] ?? 0);
    
    if ($productId <= 0) {
        jsonResponse(['error' => 'Invalid product ID'], 400);
    }
    
    if (!isset($_SESSION['cart'][$productId])) {
        jsonResponse(['error' => 'Item not found in cart'], 404);
    }
    
    unset($_SESSION['cart'][$productId]);
    
    $totalItems = array_sum(array_column($_SESSION['cart'], 'quantity'));
    
    jsonResponse([
        'success' => true,
        'message' => 'Item removed from cart',
        'cart_count' => $totalItems
    ]);
}

function handleClearCart() {
    $_SESSION['cart'] = [];
    
    jsonResponse([
        'success' => true,
        'message' => 'Cart cleared',
        'cart_count' => 0
    ]);
}

function handleGetCartCount() {
    $totalItems = array_sum(array_column($_SESSION['cart'] ?? [], 'quantity'));
    
    jsonResponse([
        'success' => true,
        'cart_count' => $totalItems
    ]);
}
?>