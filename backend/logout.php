<?php
// Logout API for Coffee Shop
// This file handles user logout via AJAX

require_once 'config.php';

// Check if user is logged in
if (!isset($_SESSION['user_id'])) {
    jsonResponse(['error' => 'Not logged in'], 401);
}

// Handle POST request for logout
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    // Store user info for response
    $userId = $_SESSION['user_id'];
    $userName = $_SESSION['user_name'] ?? 'User';
    
    // Clear all session data
    session_unset();
    session_destroy();
    
    // Start a new session for guest browsing if needed
    session_start();
    
    jsonResponse([
        'success' => true,
        'message' => 'Logged out successfully',
        'user_id' => $userId,
        'user_name' => $userName
    ]);
} else {
    jsonResponse(['error' => 'Only POST method allowed'], 405);
}
?>