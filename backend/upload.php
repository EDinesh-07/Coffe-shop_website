<?php
// Image Upload API for Coffee Shop
// This file handles image upload operations for products

require_once 'config.php';

// Require admin access
requireAdmin();

// Only accept POST requests
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    jsonResponse(['error' => 'Method not allowed'], 405);
}

// Check if file was uploaded
if (!isset($_FILES['image']) || $_FILES['image']['error'] !== UPLOAD_ERR_OK) {
    jsonResponse(['error' => 'No file uploaded or upload error'], 400);
}

$file = $_FILES['image'];

// Validate file type
$allowedTypes = ['image/jpeg', 'image/jpg', 'image/png', 'image/gif', 'image/webp'];
$fileType = mime_content_type($file['tmp_name']);

if (!in_array($fileType, $allowedTypes)) {
    jsonResponse(['error' => 'Invalid file type. Only JPEG, PNG, GIF, and WebP images are allowed'], 400);
}

// Validate file size (max 5MB)
$maxSize = 5 * 1024 * 1024; // 5MB in bytes
if ($file['size'] > $maxSize) {
    jsonResponse(['error' => 'File size too large. Maximum 5MB allowed'], 400);
}

// Create uploads directory if it doesn't exist
$uploadDir = dirname(__DIR__) . '/uploads/products/';
if (!is_dir($uploadDir)) {
    if (!mkdir($uploadDir, 0755, true)) {
        jsonResponse(['error' => 'Failed to create upload directory'], 500);
    }
}

// Generate unique filename
$extension = pathinfo($file['name'], PATHINFO_EXTENSION);
$filename = 'product_' . uniqid() . '_' . time() . '.' . $extension;
$filepath = $uploadDir . $filename;

// Move uploaded file
if (!move_uploaded_file($file['tmp_name'], $filepath)) {
    jsonResponse(['error' => 'Failed to save uploaded file'], 500);
}

// Generate thumbnail
$thumbnailPath = $uploadDir . 'thumb_' . $filename;
createThumbnail($filepath, $thumbnailPath, 300, 300);

// Return success response
$imageUrl = 'uploads/products/' . $filename;
$thumbnailUrl = 'uploads/products/thumb_' . $filename;

jsonResponse([
    'success' => true,
    'message' => 'Image uploaded successfully',
    'image_url' => $imageUrl,
    'thumbnail_url' => $thumbnailUrl,
    'filename' => $filename
]);

/**
 * Create a thumbnail image
 */
function createThumbnail($sourcePath, $thumbnailPath, $width, $height) {
    try {
        $imageInfo = getimagesize($sourcePath);
        if (!$imageInfo) {
            return false;
        }
        
        $sourceWidth = $imageInfo[0];
        $sourceHeight = $imageInfo[1];
        $imageType = $imageInfo[2];
        
        // Create source image resource
        switch ($imageType) {
            case IMAGETYPE_JPEG:
                $sourceImage = imagecreatefromjpeg($sourcePath);
                break;
            case IMAGETYPE_PNG:
                $sourceImage = imagecreatefrompng($sourcePath);
                break;
            case IMAGETYPE_GIF:
                $sourceImage = imagecreatefromgif($sourcePath);
                break;
            case IMAGETYPE_WEBP:
                $sourceImage = imagecreatefromwebp($sourcePath);
                break;
            default:
                return false;
        }
        
        if (!$sourceImage) {
            return false;
        }
        
        // Calculate dimensions for aspect ratio preservation
        $aspectRatio = $sourceWidth / $sourceHeight;
        
        if ($width / $height > $aspectRatio) {
            $thumbnailWidth = $height * $aspectRatio;
            $thumbnailHeight = $height;
        } else {
            $thumbnailWidth = $width;
            $thumbnailHeight = $width / $aspectRatio;
        }
        
        // Create thumbnail image
        $thumbnailImage = imagecreatetruecolor($thumbnailWidth, $thumbnailHeight);
        
        // Preserve transparency for PNG and GIF
        if ($imageType == IMAGETYPE_PNG || $imageType == IMAGETYPE_GIF) {
            imagealphablending($thumbnailImage, false);
            imagesavealpha($thumbnailImage, true);
            $transparent = imagecolorallocatealpha($thumbnailImage, 255, 255, 255, 127);
            imagefilledrectangle($thumbnailImage, 0, 0, $thumbnailWidth, $thumbnailHeight, $transparent);
        }
        
        // Resize image
        imagecopyresampled(
            $thumbnailImage, $sourceImage,
            0, 0, 0, 0,
            $thumbnailWidth, $thumbnailHeight,
            $sourceWidth, $sourceHeight
        );
        
        // Save thumbnail
        switch ($imageType) {
            case IMAGETYPE_JPEG:
                imagejpeg($thumbnailImage, $thumbnailPath, 90);
                break;
            case IMAGETYPE_PNG:
                imagepng($thumbnailImage, $thumbnailPath);
                break;
            case IMAGETYPE_GIF:
                imagegif($thumbnailImage, $thumbnailPath);
                break;
            case IMAGETYPE_WEBP:
                imagewebp($thumbnailImage, $thumbnailPath, 90);
                break;
        }
        
        // Clean up memory
        imagedestroy($sourceImage);
        imagedestroy($thumbnailImage);
        
        return true;
    } catch (Exception $e) {
        error_log('Thumbnail creation error: ' . $e->getMessage());
        return false;
    }
}
?>