<?php
// Register API for Coffee Shop
// This file handles user registration via AJAX

require_once 'config.php';

// Only accept POST requests
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    jsonResponse(['error' => 'Method not allowed'], 405);
}

// Get JSON input
$input = json_decode(file_get_contents('php://input'), true);
if (!$input) {
    // Fallback to form data
    $input = $_POST;
}

$name = trim($input['name'] ?? '');
$email = trim($input['email'] ?? '');
$phone = trim($input['phone'] ?? '');
$role = $input['role'] ?? 'customer';
$password = $input['password'] ?? '';
$confirmPassword = $input['confirm_password'] ?? '';

// Validation
if (empty($name) || empty($email) || empty($password)) {
    jsonResponse(['error' => 'All fields are required'], 400);
}

if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    jsonResponse(['error' => 'Invalid email format'], 400);
}

if (strlen($password) < PASSWORD_MIN_LENGTH) {
    jsonResponse(['error' => 'Password must be at least ' . PASSWORD_MIN_LENGTH . ' characters long'], 400);
}

if ($password !== $confirmPassword) {
    jsonResponse(['error' => 'Passwords do not match'], 400);
}

// Validate role
if (!in_array($role, ['customer', 'admin'])) {
    jsonResponse(['error' => 'Invalid account type selected'], 400);
}

// Try database registration first
try {
    $pdo = getDBConnection();
    
    // Check if email already exists
    $stmt = $pdo->prepare('SELECT id FROM users WHERE email = ?');
    $stmt->execute([$email]);
    
    if ($stmt->fetch()) {
        jsonResponse(['error' => 'Email already registered'], 409);
    }
    
    // Hash password
    $passwordHash = password_hash($password, PASSWORD_DEFAULT);
    
    // Insert new user
    $stmt = $pdo->prepare('
        INSERT INTO users (name, email, phone, password_hash, role, active, created_at) 
        VALUES (?, ?, ?, ?, ?, ?, NOW())
    ');
    
    $stmt->execute([$name, $email, $phone, $passwordHash, $role, 1]);
    
    $userId = $pdo->lastInsertId();
    
    jsonResponse([
        'success' => true,
        'message' => ucfirst($role) . ' account registered successfully! You can now login.',
        'user_id' => $userId,
        'role' => $role,
        'redirect' => 'login.html'
    ]);
    
} catch (Exception $e) {
    // If database fails, show the actual error for debugging
    jsonResponse([
        'error' => 'Registration failed: ' . $e->getMessage(),
        'debug' => 'Database connection or query failed'
    ], 500);
}
?>