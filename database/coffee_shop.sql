-- =====================================================
-- Coffee Shop Database - Complete Setup Script
-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 29, 2025 at 01:00 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12
-- 
-- Instructions:
-- 1. Copy this entire file content
-- 2. Paste it into your MySQL query interface (phpMyAdmin, MySQL Workbench, command line, etc.)
-- 3. Execute the query
-- 4. The database 'coffee_shop' will be created with all tables and data
-- =====================================================

-- Drop database if exists (for fresh installation)
DROP DATABASE IF EXISTS coffee_shop;

-- Create database with proper character set for international support
CREATE DATABASE coffee_shop 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

-- Select the database to use
USE coffee_shop;

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

-- --------------------------------------------------------

--
-- Table structure for table `admin_activity_log`
--

CREATE TABLE `admin_activity_log` (
  `id` int(11) NOT NULL,
  `admin_id` int(11) NOT NULL,
  `action` varchar(100) NOT NULL,
  `resource_type` varchar(50) NOT NULL,
  `resource_id` int(11) DEFAULT NULL,
  `old_values` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`old_values`)),
  `new_values` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`new_values`)),
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `cart`
--

CREATE TABLE `cart` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL DEFAULT 1,
  `size` varchar(50) DEFAULT NULL,
  `customizations` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`customizations`)),
  `special_instructions` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cart`
--

INSERT INTO `cart` (`id`, `user_id`, `product_id`, `quantity`, `size`, `customizations`, `special_instructions`, `created_at`, `updated_at`) VALUES
(1, 3, 7, 1, 'Large', NULL, NULL, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(2, 3, 23, 2, NULL, NULL, NULL, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(3, 4, 19, 1, 'Medium', NULL, NULL, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(4, 5, 1, 2, NULL, NULL, NULL, '2025-09-29 12:47:43', '2025-09-29 12:47:43');

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

CREATE TABLE `categories` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `slug` varchar(100) NOT NULL,
  `description` text DEFAULT NULL,
  `image_url` varchar(500) DEFAULT NULL,
  `sort_order` int(11) DEFAULT 0,
  `active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`id`, `name`, `slug`, `description`, `image_url`, `sort_order`, `active`, `created_at`, `updated_at`) VALUES
(1, 'Espresso', 'espresso', 'Rich and bold espresso-based drinks', NULL, 1, 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(2, 'Americano', 'americano', 'Classic americano coffee variations', NULL, 2, 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(3, 'Latte', 'latte', 'Creamy latte with steamed milk', NULL, 3, 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(4, 'Cappuccino', 'cappuccino', 'Perfect balance of espresso and foam', NULL, 4, 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(5, 'Macchiato', 'macchiato', 'Espresso \"marked\" with steamed milk', NULL, 5, 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(6, 'Mocha', 'mocha', 'Chocolate-infused coffee drinks', NULL, 6, 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(7, 'Cold Brew', 'cold_brew', 'Smooth cold-brewed coffee', NULL, 7, 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(8, 'Frappuccino', 'frappuccino', 'Blended ice coffee drinks', NULL, 8, 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(9, 'Tea', 'tea', 'Premium tea selection', NULL, 9, 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(10, 'Pastries', 'pastries', 'Fresh baked pastries and snacks', NULL, 10, 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43');

-- --------------------------------------------------------

--
-- Table structure for table `coupons`
--

CREATE TABLE `coupons` (
  `id` int(11) NOT NULL,
  `code` varchar(50) NOT NULL,
  `name` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `type` enum('percentage','fixed_amount','free_shipping') NOT NULL,
  `value` decimal(10,2) NOT NULL,
  `minimum_order_amount` decimal(10,2) DEFAULT 0.00,
  `maximum_discount_amount` decimal(10,2) DEFAULT NULL,
  `usage_limit` int(11) DEFAULT NULL,
  `usage_count` int(11) DEFAULT 0,
  `user_usage_limit` int(11) DEFAULT 1,
  `valid_from` timestamp NOT NULL DEFAULT current_timestamp(),
  `valid_until` timestamp NULL DEFAULT NULL,
  `applicable_products` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`applicable_products`)),
  `applicable_categories` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`applicable_categories`)),
  `active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `coupons`
--

INSERT INTO `coupons` (`id`, `code`, `name`, `description`, `type`, `value`, `minimum_order_amount`, `maximum_discount_amount`, `usage_limit`, `usage_count`, `user_usage_limit`, `valid_from`, `valid_until`, `applicable_products`, `applicable_categories`, `active`, `created_at`, `updated_at`) VALUES
(1, 'WELCOME10', 'Welcome Discount', 'Get 10% off your first order', 'percentage', 10.00, 5.00, NULL, 100, 0, 1, '2025-09-29 12:47:43', '2025-12-31 18:29:59', NULL, NULL, 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(2, 'SAVE5', 'Save $5', 'Get $5 off orders over $20', 'fixed_amount', 5.00, 20.00, NULL, 50, 0, 1, '2025-09-29 12:47:43', '2025-12-31 18:29:59', NULL, NULL, 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(3, 'FREESHIP', 'Free Delivery', 'Free delivery on orders over $15', 'free_shipping', 0.00, 15.00, NULL, NULL, 0, 1, '2025-09-29 12:47:43', '2025-12-31 18:29:59', NULL, NULL, 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43');

-- --------------------------------------------------------

--
-- Table structure for table `coupon_usage`
--

CREATE TABLE `coupon_usage` (
  `id` int(11) NOT NULL,
  `coupon_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `discount_amount` decimal(10,2) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `loyalty_points`
--

CREATE TABLE `loyalty_points` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `order_id` int(11) DEFAULT NULL,
  `points` int(11) NOT NULL,
  `type` enum('earned','redeemed','expired','bonus') NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `loyalty_points`
--

INSERT INTO `loyalty_points` (`id`, `user_id`, `order_id`, `points`, `type`, `description`, `expires_at`, `created_at`) VALUES
(1, 2, 1, 13, 'earned', 'Points earned from order ORD001', NULL, '2025-09-29 12:47:43'),
(2, 3, 2, 10, 'earned', 'Points earned from order ORD002', NULL, '2025-09-29 12:47:43'),
(3, 4, 3, 17, 'earned', 'Points earned from order ORD003', NULL, '2025-09-29 12:47:43'),
(4, 5, 4, 7, 'earned', 'Points earned from order ORD004', NULL, '2025-09-29 12:47:43'),
(5, 6, 5, 13, 'earned', 'Points earned from order ORD005', NULL, '2025-09-29 12:47:43'),
(6, 2, NULL, 50, 'bonus', 'Welcome bonus points', NULL, '2025-09-29 12:47:43');

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `order_number` varchar(20) NOT NULL,
  `status` enum('pending','paid','preparing','ready','completed','cancelled') DEFAULT 'pending',
  `subtotal` decimal(10,2) NOT NULL,
  `tax_amount` decimal(10,2) DEFAULT 0.00,
  `tip_amount` decimal(10,2) DEFAULT 0.00,
  `delivery_fee` decimal(10,2) DEFAULT 0.00,
  `discount_amount` decimal(10,2) DEFAULT 0.00,
  `total` decimal(10,2) NOT NULL,
  `currency` varchar(3) DEFAULT 'USD',
  `order_type` enum('pickup','delivery','dine_in') DEFAULT 'pickup',
  `payment_method` enum('cash','card','paypal','apple_pay','google_pay') DEFAULT NULL,
  `payment_status` enum('pending','processing','completed','failed','refunded') DEFAULT 'pending',
  `payment_transaction_id` varchar(255) DEFAULT NULL,
  `special_instructions` text DEFAULT NULL,
  `estimated_ready_time` timestamp NULL DEFAULT NULL,
  `completed_at` timestamp NULL DEFAULT NULL,
  `cancelled_at` timestamp NULL DEFAULT NULL,
  `cancellation_reason` text DEFAULT NULL,
  `customer_rating` int(11) DEFAULT NULL CHECK (`customer_rating` >= 1 and `customer_rating` <= 5),
  `customer_feedback` text DEFAULT NULL,
  `billing_name` varchar(255) DEFAULT NULL,
  `billing_email` varchar(255) DEFAULT NULL,
  `billing_phone` varchar(20) DEFAULT NULL,
  `billing_address` text DEFAULT NULL,
  `billing_city` varchar(100) DEFAULT NULL,
  `billing_state` varchar(50) DEFAULT NULL,
  `billing_zip` varchar(20) DEFAULT NULL,
  `billing_country` varchar(100) DEFAULT NULL,
  `delivery_name` varchar(255) DEFAULT NULL,
  `delivery_phone` varchar(20) DEFAULT NULL,
  `delivery_address` text DEFAULT NULL,
  `delivery_city` varchar(100) DEFAULT NULL,
  `delivery_state` varchar(50) DEFAULT NULL,
  `delivery_zip` varchar(20) DEFAULT NULL,
  `delivery_country` varchar(100) DEFAULT NULL,
  `delivery_instructions` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`id`, `user_id`, `order_number`, `status`, `subtotal`, `tax_amount`, `tip_amount`, `delivery_fee`, `discount_amount`, `total`, `currency`, `order_type`, `payment_method`, `payment_status`, `payment_transaction_id`, `special_instructions`, `estimated_ready_time`, `completed_at`, `cancelled_at`, `cancellation_reason`, `customer_rating`, `customer_feedback`, `billing_name`, `billing_email`, `billing_phone`, `billing_address`, `billing_city`, `billing_state`, `billing_zip`, `billing_country`, `delivery_name`, `delivery_phone`, `delivery_address`, `delivery_city`, `delivery_state`, `delivery_zip`, `delivery_country`, `delivery_instructions`, `created_at`, `updated_at`) VALUES
(1, 2, 'ORD001', 'completed', 12.48, 1.00, 0.00, 0.00, 0.00, 13.48, 'USD', 'pickup', 'card', 'completed', NULL, NULL, NULL, '2025-09-19 13:02:43', NULL, NULL, NULL, NULL, 'John Smith', 'john@example.com', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2025-09-19 12:47:43', '2025-09-29 12:47:43'),
(2, 3, 'ORD002', 'preparing', 8.98, 0.72, 0.00, 0.00, 0.00, 9.70, 'USD', 'pickup', 'card', 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Jane Doe', 'jane@example.com', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2025-09-25 12:47:43', '2025-09-29 12:47:43'),
(3, 4, 'ORD003', 'pending', 15.97, 1.28, 0.00, 0.00, 0.00, 17.25, 'USD', 'delivery', 'paypal', 'pending', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Mike Johnson', 'mike@example.com', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2025-09-27 12:47:43', '2025-09-29 12:47:43'),
(4, 5, 'ORD004', 'completed', 6.49, 0.52, 0.00, 0.00, 0.00, 7.01, 'USD', 'pickup', 'cash', 'completed', NULL, NULL, NULL, '2025-09-29 13:02:43', NULL, NULL, NULL, NULL, 'Sarah Wilson', 'sarah@example.com', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(5, 6, 'ORD005', 'ready', 11.98, 0.96, 0.00, 0.00, 0.00, 12.94, 'USD', 'pickup', 'card', 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'David Brown', 'david@example.com', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2025-09-29 08:47:43', '2025-09-29 12:47:43');

-- --------------------------------------------------------

--
-- Table structure for table `order_items`
--

CREATE TABLE `order_items` (
  `id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL DEFAULT 1,
  `unit_price` decimal(10,2) NOT NULL,
  `total_price` decimal(10,2) NOT NULL,
  `size` varchar(50) DEFAULT NULL,
  `customizations` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`customizations`)),
  `special_instructions` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `order_items`
--

INSERT INTO `order_items` (`id`, `order_id`, `product_id`, `quantity`, `unit_price`, `total_price`, `size`, `customizations`, `special_instructions`, `created_at`) VALUES
(1, 1, 4, 1, 5.49, 5.49, 'Large', NULL, NULL, '2025-09-29 12:47:43'),
(2, 1, 5, 1, 5.99, 5.99, 'Medium', NULL, NULL, '2025-09-29 12:47:43'),
(3, 1, 21, 1, 2.99, 2.99, NULL, NULL, NULL, '2025-09-29 12:47:43'),
(4, 2, 1, 1, 2.99, 2.99, NULL, NULL, NULL, '2025-09-29 12:47:43'),
(5, 2, 11, 1, 4.99, 4.99, 'Large', NULL, NULL, '2025-09-29 12:47:43'),
(6, 2, 23, 1, 3.99, 3.99, NULL, NULL, NULL, '2025-09-29 12:47:43'),
(7, 3, 16, 1, 6.49, 6.49, 'Large', NULL, NULL, '2025-09-29 12:47:43'),
(8, 3, 18, 1, 6.99, 6.99, 'Medium', NULL, NULL, '2025-09-29 12:47:43'),
(9, 3, 22, 1, 3.49, 3.49, NULL, NULL, NULL, '2025-09-29 12:47:43'),
(10, 4, 16, 1, 6.49, 6.49, 'Medium', NULL, NULL, '2025-09-29 12:47:43'),
(11, 5, 15, 1, 4.49, 4.49, 'Large', NULL, NULL, '2025-09-29 12:47:43'),
(12, 5, 20, 1, 5.49, 5.49, 'Large', NULL, NULL, '2025-09-29 12:47:43'),
(13, 5, 24, 1, 3.49, 3.49, NULL, NULL, NULL, '2025-09-29 12:47:43');

-- --------------------------------------------------------

--
-- Stand-in structure for view `order_summary`
-- (See below for the actual view)
--
CREATE TABLE `order_summary` (
`id` int(11)
,`order_number` varchar(20)
,`user_id` int(11)
,`customer_name` varchar(255)
,`customer_email` varchar(255)
,`status` enum('pending','paid','preparing','ready','completed','cancelled')
,`total` decimal(10,2)
,`order_type` enum('pickup','delivery','dine_in')
,`payment_status` enum('pending','processing','completed','failed','refunded')
,`created_at` timestamp
,`item_count` bigint(21)
);

-- --------------------------------------------------------

--
-- Table structure for table `products`
--

CREATE TABLE `products` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `description` text NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `category` enum('espresso','americano','latte','cappuccino','macchiato','mocha','cold_brew','frappuccino','tea','pastries') NOT NULL,
  `category_id` int(11) DEFAULT NULL,
  `image_url` varchar(500) DEFAULT NULL,
  `gallery` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`gallery`)),
  `stock` int(11) DEFAULT 0,
  `sku` varchar(100) DEFAULT NULL,
  `weight` decimal(8,2) DEFAULT NULL,
  `calories` int(11) DEFAULT NULL,
  `caffeine_content` int(11) DEFAULT NULL,
  `allergens` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`allergens`)),
  `ingredients` text DEFAULT NULL,
  `featured` tinyint(1) DEFAULT 0,
  `active` tinyint(1) DEFAULT 1,
  `temperature` enum('hot','cold','both') DEFAULT 'hot',
  `size_options` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`size_options`)),
  `customization_options` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`customization_options`)),
  `rating` decimal(3,2) DEFAULT 0.00,
  `review_count` int(11) DEFAULT 0,
  `sales_count` int(11) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `products`
--

INSERT INTO `products` (`id`, `name`, `description`, `price`, `category`, `category_id`, `image_url`, `gallery`, `stock`, `sku`, `weight`, `calories`, `caffeine_content`, `allergens`, `ingredients`, `featured`, `active`, `temperature`, `size_options`, `customization_options`, `rating`, `review_count`, `sales_count`, `created_at`, `updated_at`) VALUES
(1, 'Classic Espresso', 'Rich, full-bodied espresso shot with perfect crema. Our signature blend of premium Arabica beans.', 2.99, 'espresso', 1, 'products/espresso-classic.jpg', NULL, 100, 'ESP001', NULL, 5, 63, NULL, 'Premium Arabica coffee beans', 1, 1, 'hot', NULL, NULL, 5.00, 1, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(2, 'Double Espresso', 'Double shot of our classic espresso for the ultimate coffee experience.', 4.99, 'espresso', 1, 'products/espresso-double.jpg', NULL, 100, 'ESP002', NULL, 10, 126, NULL, 'Premium Arabica coffee beans (double shot)', 0, 1, 'hot', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(3, 'Espresso Romano', 'Traditional espresso served with a twist of lemon peel.', 3.49, 'espresso', 1, 'products/espresso-romano.jpg', NULL, 50, 'ESP003', NULL, 5, 63, NULL, 'Premium Arabica coffee beans, lemon peel', 0, 1, 'hot', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(4, 'Classic Americano', 'Espresso diluted with hot water for a smooth, rich coffee experience.', 3.99, 'americano', 2, 'products/americano-classic.jpg', NULL, 100, 'AME001', NULL, 15, 63, NULL, 'Premium Arabica coffee beans, hot water', 1, 1, 'both', NULL, NULL, 5.00, 1, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(5, 'Iced Americano', 'Our classic americano served over ice with cold water.', 4.49, 'americano', 2, 'products/americano-iced.jpg', NULL, 80, 'AME002', NULL, 15, 63, NULL, 'Premium Arabica coffee beans, cold water, ice', 0, 1, 'cold', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(6, 'Long Black', 'Australian-style americano with espresso poured over hot water.', 4.29, 'americano', 2, 'products/americano-long-black.jpg', NULL, 60, 'AME003', NULL, 15, 63, NULL, 'Premium Arabica coffee beans, hot water', 0, 1, 'hot', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(7, 'Classic Latte', 'Smooth espresso with steamed milk and light foam. A coffee shop favorite.', 5.49, 'latte', 3, 'products/latte-classic.jpg', NULL, 100, 'LAT001', NULL, 150, 63, NULL, 'Premium Arabica coffee beans, whole milk', 1, 1, 'both', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(8, 'Vanilla Latte', 'Our classic latte enhanced with rich vanilla syrup.', 5.99, 'latte', 3, 'products/latte-vanilla.jpg', NULL, 80, 'LAT002', NULL, 180, 63, NULL, 'Premium Arabica coffee beans, whole milk, vanilla syrup', 1, 1, 'both', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(9, 'Caramel Latte', 'Decadent latte with sweet caramel syrup and caramel drizzle.', 6.49, 'latte', 3, 'products/latte-caramel.jpg', NULL, 70, 'LAT003', NULL, 220, 63, NULL, 'Premium Arabica coffee beans, whole milk, caramel syrup', 0, 1, 'both', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(10, 'Hazelnut Latte', 'Nutty and aromatic latte with premium hazelnut flavoring.', 5.99, 'latte', 3, 'products/latte-hazelnut.jpg', NULL, 60, 'LAT004', NULL, 190, 63, NULL, 'Premium Arabica coffee beans, whole milk, hazelnut syrup', 0, 1, 'both', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(11, 'Classic Cappuccino', 'Perfect balance of espresso, steamed milk, and dense foam.', 4.99, 'cappuccino', 4, 'products/cappuccino-classic.jpg', NULL, 100, 'CAP001', NULL, 80, 63, NULL, 'Premium Arabica coffee beans, whole milk', 1, 1, 'hot', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(12, 'Cinnamon Cappuccino', 'Traditional cappuccino dusted with aromatic cinnamon.', 5.49, 'cappuccino', 4, 'products/cappuccino-cinnamon.jpg', NULL, 70, 'CAP002', NULL, 85, 63, NULL, 'Premium Arabica coffee beans, whole milk, cinnamon', 0, 1, 'hot', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(13, 'Dry Cappuccino', 'Extra foamy cappuccino with minimal steamed milk.', 4.99, 'cappuccino', 4, 'products/cappuccino-dry.jpg', NULL, 50, 'CAP003', NULL, 60, 63, NULL, 'Premium Arabica coffee beans, milk foam', 0, 1, 'hot', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(14, 'Caramel Macchiato', 'Espresso \"marked\" with vanilla steamed milk and caramel drizzle.', 5.99, 'macchiato', 5, 'products/macchiato-caramel.jpg', NULL, 80, 'MAC001', NULL, 240, 75, NULL, 'Premium Arabica coffee beans, whole milk, vanilla syrup, caramel sauce', 1, 1, 'both', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(15, 'Classic Macchiato', 'Traditional espresso macchiato with a dollop of foam.', 4.49, 'macchiato', 5, 'products/macchiato-classic.jpg', NULL, 60, 'MAC002', NULL, 20, 75, NULL, 'Premium Arabica coffee beans, milk foam', 0, 1, 'hot', NULL, NULL, 4.00, 1, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(16, 'Coconut Macchiato', 'Tropical twist on the classic with coconut milk and coconut flakes.', 6.49, 'macchiato', 5, 'products/macchiato-coconut.jpg', NULL, 40, 'MAC003', NULL, 180, 75, NULL, 'Premium Arabica coffee beans, coconut milk, coconut flakes', 0, 1, 'both', NULL, NULL, 5.00, 1, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(17, 'Classic Mocha', 'Perfect blend of espresso, chocolate, and steamed milk topped with whipped cream.', 6.49, 'mocha', 6, 'products/mocha-classic.jpg', NULL, 90, 'MOC001', NULL, 350, 95, NULL, 'Premium Arabica coffee beans, chocolate syrup, whole milk, whipped cream', 1, 1, 'both', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(18, 'White Chocolate Mocha', 'Luxurious white chocolate mocha with espresso and steamed milk.', 6.99, 'mocha', 6, 'products/mocha-white.jpg', NULL, 70, 'MOC002', NULL, 380, 95, NULL, 'Premium Arabica coffee beans, white chocolate syrup, whole milk, whipped cream', 0, 1, 'both', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(19, 'Dark Chocolate Mocha', 'Rich dark chocolate mocha for the ultimate indulgence.', 6.99, 'mocha', 6, 'products/mocha-dark.jpg', NULL, 60, 'MOC003', NULL, 320, 95, NULL, 'Premium Arabica coffee beans, dark chocolate syrup, whole milk, whipped cream', 0, 1, 'both', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(20, 'Classic Cold Brew', 'Smooth, less acidic coffee steeped cold for 12+ hours.', 4.49, 'cold_brew', 7, 'products/coldbrew-classic.jpg', NULL, 100, 'COL001', NULL, 5, 200, NULL, 'Premium Arabica coffee beans, cold water', 1, 1, 'cold', NULL, NULL, 5.00, 1, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(21, 'Vanilla Cold Brew', 'Our signature cold brew enhanced with vanilla syrup.', 4.99, 'cold_brew', 7, 'products/coldbrew-vanilla.jpg', NULL, 80, 'COL002', NULL, 45, 200, NULL, 'Premium Arabica coffee beans, cold water, vanilla syrup', 0, 1, 'cold', NULL, NULL, 4.00, 1, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(22, 'Nitro Cold Brew', 'Cold brew infused with nitrogen for a creamy, smooth texture.', 5.49, 'cold_brew', 7, 'products/coldbrew-nitro.jpg', NULL, 50, 'COL003', NULL, 5, 200, NULL, 'Premium Arabica coffee beans, cold water, nitrogen', 1, 1, 'cold', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(23, 'Coffee Frappuccino', 'Blended iced coffee drink with whipped cream topping.', 6.99, 'frappuccino', 8, 'products/frappuccino-coffee.jpg', NULL, 80, 'FRA001', NULL, 420, 95, NULL, 'Premium Arabica coffee, milk, ice, whipped cream, sugar', 1, 1, 'cold', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(24, 'Caramel Frappuccino', 'Blended coffee with caramel syrup and caramel drizzle.', 7.49, 'frappuccino', 8, 'products/frappuccino-caramel.jpg', NULL, 70, 'FRA002', NULL, 470, 95, NULL, 'Premium Arabica coffee, milk, caramel syrup, ice, whipped cream, caramel sauce', 1, 1, 'cold', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(25, 'Mocha Frappuccino', 'Chocolate and coffee blended with ice and topped with whipped cream.', 7.49, 'frappuccino', 8, 'products/frappuccino-mocha.jpg', NULL, 60, 'FRA003', NULL, 450, 95, NULL, 'Premium Arabica coffee, chocolate syrup, milk, ice, whipped cream', 0, 1, 'cold', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(26, 'Earl Grey Tea', 'Classic bergamot-infused black tea blend.', 3.49, 'tea', 9, 'products/tea-earl-grey.jpg', NULL, 100, 'TEA001', NULL, 2, 40, NULL, 'Black tea, bergamot oil', 0, 1, 'hot', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(27, 'Green Tea', 'Antioxidant-rich green tea with delicate flavor.', 3.29, 'tea', 9, 'products/tea-green.jpg', NULL, 100, 'TEA002', NULL, 2, 25, NULL, 'Premium green tea leaves', 0, 1, 'both', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(28, 'Chamomile Tea', 'Caffeine-free herbal tea perfect for relaxation.', 3.29, 'tea', 9, 'products/tea-chamomile.jpg', NULL, 80, 'TEA003', NULL, 2, 0, NULL, 'Dried chamomile flowers', 0, 1, 'hot', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(29, 'Chai Latte', 'Spiced black tea with steamed milk and aromatic spices.', 5.49, 'tea', 9, 'products/tea-chai-latte.jpg', NULL, 70, 'TEA004', NULL, 120, 40, NULL, 'Black tea, spices (cinnamon, cardamom, ginger), whole milk', 1, 1, 'both', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(30, 'Croissant', 'Buttery, flaky French pastry perfect with coffee.', 2.99, 'pastries', 10, 'products/pastry-croissant.jpg', NULL, 30, 'PAS001', NULL, 280, 0, NULL, 'Flour, butter, yeast, salt', 0, 1, 'both', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(31, 'Chocolate Croissant', 'Classic croissant filled with rich dark chocolate.', 3.49, 'pastries', 10, 'products/pastry-chocolate-croissant.jpg', NULL, 25, 'PAS002', NULL, 350, 0, NULL, 'Flour, butter, dark chocolate, yeast, salt', 0, 1, 'both', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(32, 'Blueberry Muffin', 'Fresh baked muffin bursting with wild blueberries.', 3.99, 'pastries', 10, 'products/pastry-blueberry-muffin.jpg', NULL, 40, 'PAS003', NULL, 380, 0, NULL, 'Flour, blueberries, eggs, butter, sugar', 1, 1, 'both', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(33, 'Banana Bread', 'Moist, homemade banana bread slice.', 3.49, 'pastries', 10, 'products/pastry-banana-bread.jpg', NULL, 20, 'PAS004', NULL, 320, 0, NULL, 'Bananas, flour, eggs, butter, sugar, nuts', 0, 1, 'both', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(34, 'Danish Pastry', 'Flaky pastry with sweet cream cheese filling.', 4.49, 'pastries', 10, 'products/pastry-danish.jpg', NULL, 15, 'PAS005', NULL, 420, 0, NULL, 'Flour, butter, cream cheese, sugar, eggs', 0, 1, 'both', NULL, NULL, 0.00, 0, 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43');

-- --------------------------------------------------------

--
-- Stand-in structure for view `product_summary`
-- (See below for the actual view)
--
CREATE TABLE `product_summary` (
`id` int(11)
,`name` varchar(255)
,`description` text
,`price` decimal(10,2)
,`category` enum('espresso','americano','latte','cappuccino','macchiato','mocha','cold_brew','frappuccino','tea','pastries')
,`category_name` varchar(100)
,`image_url` varchar(500)
,`stock` int(11)
,`featured` tinyint(1)
,`rating` decimal(3,2)
,`review_count` int(11)
,`sales_count` int(11)
,`active` tinyint(1)
,`created_at` timestamp
);

-- --------------------------------------------------------

--
-- Table structure for table `reviews`
--

CREATE TABLE `reviews` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `order_id` int(11) DEFAULT NULL,
  `rating` int(11) NOT NULL CHECK (`rating` >= 1 and `rating` <= 5),
  `title` varchar(255) DEFAULT NULL,
  `comment` text DEFAULT NULL,
  `verified_purchase` tinyint(1) DEFAULT 0,
  `helpful_count` int(11) DEFAULT 0,
  `active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `reviews`
--

INSERT INTO `reviews` (`id`, `user_id`, `product_id`, `order_id`, `rating`, `title`, `comment`, `verified_purchase`, `helpful_count`, `active`, `created_at`, `updated_at`) VALUES
(1, 2, 4, 1, 5, 'Perfect Latte!', 'The Classic Latte is absolutely perfect. Smooth, creamy, and the right balance of coffee and milk.', 1, 0, 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(2, 2, 21, 1, 4, 'Good croissant', 'Flaky and buttery, goes great with coffee. Could be a bit warmer.', 1, 0, 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(3, 3, 1, 2, 5, 'Best Espresso in Town', 'Rich, bold flavor with perfect crema. This is how espresso should taste!', 1, 0, 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(4, 4, 16, 4, 5, 'Amazing Mocha', 'The perfect blend of chocolate and coffee. Will definitely order again!', 1, 0, 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(5, 6, 15, 5, 4, 'Great Cold Brew', 'Smooth and less acidic than regular coffee. Perfect for hot days.', 1, 0, 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(6, 6, 20, 5, 5, 'Love the Chai Latte', 'Perfect spice blend and creamy texture. Best chai latte I have had!', 1, 0, 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43');

--
-- Triggers `reviews`
--
DELIMITER $$
CREATE TRIGGER `update_product_rating_after_review_delete` AFTER DELETE ON `reviews` FOR EACH ROW BEGIN
    UPDATE products 
    SET 
        rating = COALESCE((SELECT AVG(rating) FROM reviews WHERE product_id = OLD.product_id AND active = 1), 0),
        review_count = (SELECT COUNT(*) FROM reviews WHERE product_id = OLD.product_id AND active = 1)
    WHERE id = OLD.product_id;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_product_rating_after_review_insert` AFTER INSERT ON `reviews` FOR EACH ROW BEGIN
    UPDATE products 
    SET 
        rating = (SELECT AVG(rating) FROM reviews WHERE product_id = NEW.product_id AND active = 1),
        review_count = (SELECT COUNT(*) FROM reviews WHERE product_id = NEW.product_id AND active = 1)
    WHERE id = NEW.product_id;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `update_product_rating_after_review_update` AFTER UPDATE ON `reviews` FOR EACH ROW BEGIN
    UPDATE products 
    SET 
        rating = (SELECT AVG(rating) FROM reviews WHERE product_id = NEW.product_id AND active = 1),
        review_count = (SELECT COUNT(*) FROM reviews WHERE product_id = NEW.product_id AND active = 1)
    WHERE id = NEW.product_id;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `settings`
--

CREATE TABLE `settings` (
  `id` int(11) NOT NULL,
  `setting_key` varchar(100) NOT NULL,
  `setting_value` text DEFAULT NULL,
  `setting_type` enum('string','integer','float','boolean','json') DEFAULT 'string',
  `description` text DEFAULT NULL,
  `category` varchar(50) DEFAULT 'general',
  `is_public` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `settings`
--

INSERT INTO `settings` (`id`, `setting_key`, `setting_value`, `setting_type`, `description`, `category`, `is_public`, `created_at`, `updated_at`) VALUES
(1, 'site_name', 'Coffee Shop', 'string', 'Website name', 'general', 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(2, 'currency', 'USD', 'string', 'Default currency', 'general', 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(3, 'tax_rate', '0.08', 'float', 'Tax rate (8%)', 'financial', 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(4, 'delivery_fee', '2.99', 'float', 'Standard delivery fee', 'delivery', 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(5, 'free_delivery_threshold', '25.00', 'float', 'Minimum order for free delivery', 'delivery', 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(6, 'loyalty_points_rate', '1', 'integer', 'Points per dollar spent', 'loyalty', 0, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(7, 'business_hours', '{\"monday\": \"6:00-22:00\", \"tuesday\": \"6:00-22:00\", \"wednesday\": \"6:00-22:00\", \"thursday\": \"6:00-22:00\", \"friday\": \"6:00-23:00\", \"saturday\": \"7:00-23:00\", \"sunday\": \"7:00-21:00\"}', 'json', 'Business operating hours', 'general', 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(8, 'contact_email', 'hello@coffeeshop.com', 'string', 'Customer service email', 'contact', 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(9, 'contact_phone', '(555) 123-CAFE', 'string', 'Customer service phone', 'contact', 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43'),
(10, 'address', '123 Coffee Street, Bean City, BC 12345', 'string', 'Store address', 'contact', 1, '2025-09-29 12:47:43', '2025-09-29 12:47:43');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` enum('customer','admin') DEFAULT 'customer',
  `active` tinyint(1) DEFAULT 1,
  `email_verified` tinyint(1) DEFAULT 0,
  `phone` varchar(20) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `city` varchar(100) DEFAULT NULL,
  `state` varchar(50) DEFAULT NULL,
  `zip_code` varchar(20) DEFAULT NULL,
  `country` varchar(100) DEFAULT 'United States',
  `date_of_birth` date DEFAULT NULL,
  `preferences` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`preferences`)),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `last_login` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `password_hash`, `role`, `active`, `email_verified`, `phone`, `address`, `city`, `state`, `zip_code`, `country`, `date_of_birth`, `preferences`, `created_at`, `updated_at`, `last_login`) VALUES
(1, 'Admin User', 'admin@coffeeshop.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin', 1, 0, NULL, NULL, NULL, NULL, NULL, 'United States', NULL, NULL, '2025-09-29 12:47:43', '2025-09-29 12:47:43', NULL),
(2, 'John Smith', 'john@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'customer', 1, 0, '555-0101', '123 Main St', 'Anytown', 'CA', '90210', 'United States', NULL, NULL, '2025-09-29 12:47:43', '2025-09-29 12:47:43', NULL),
(3, 'Jane Doe', 'jane@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'customer', 1, 0, '555-0102', '456 Oak Ave', 'Somewhere', 'NY', '10001', 'United States', NULL, NULL, '2025-09-29 12:47:43', '2025-09-29 12:47:43', NULL),
(4, 'Mike Johnson', 'mike@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'customer', 1, 0, '555-0103', '789 Pine St', 'Elsewhere', 'TX', '73301', 'United States', NULL, NULL, '2025-09-29 12:47:43', '2025-09-29 12:47:43', NULL),
(5, 'Sarah Wilson', 'sarah@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'customer', 1, 0, '555-0104', '321 Elm Dr', 'Nowhere', 'FL', '33101', 'United States', NULL, NULL, '2025-09-29 12:47:43', '2025-09-29 12:47:43', NULL),
(6, 'David Brown', 'david@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'customer', 1, 0, '555-0105', '654 Maple Ln', 'Anywhere', 'WA', '98101', 'United States', NULL, NULL, '2025-09-29 12:47:43', '2025-09-29 12:47:43', NULL),
(7, 'heooeoen', 'test@example.com', '$2y$10$FM5lFpN/R6wfHwZWRrD6hODJ5.ZMHT5lkjKXjTsNUXhWTAIhYVOv6', 'customer', 1, 0, NULL, NULL, NULL, NULL, NULL, 'United States', NULL, NULL, '2025-09-29 16:56:53', '2025-09-29 16:56:53', NULL),
(8, 'Kommindala Mohan', 'mohan@gmail.com', '$2y$10$dQdblfqJOOCY65fWrqe6jO9p3/TS./OoqdXyZAMwaups7ueS4Lj1G', 'customer', 1, 0, NULL, NULL, NULL, NULL, NULL, 'United States', NULL, NULL, '2025-09-29 16:58:10', '2025-09-29 16:58:15', '2025-09-29 16:58:15'),
(9, 'Kommindala Mohan', 'mohank@gmail.com', '$2y$10$4ScOPV8pg/HaoX8Rmw6eNuzL6vmEvjC51BmF6EShT.0mOiEU7UJ8K', 'admin', 1, 0, '+918309681459', NULL, NULL, NULL, NULL, 'United States', NULL, NULL, '2025-09-29 17:28:05', '2025-09-29 17:28:13', '2025-09-29 17:28:13'),
(10, 'Kommindala Mohan', 'mohan@coffe.com', '$2y$10$y1bvuOTHEEDeujmPLI0ECuQq7rPELkTY2Z6iVXMF27pJX1Bblagem', 'admin', 1, 0, '', NULL, NULL, NULL, NULL, 'United States', NULL, NULL, '2025-12-29 11:45:13', '2025-12-29 11:45:32', '2025-12-29 11:45:32');

-- --------------------------------------------------------

--
-- Table structure for table `user_sessions`
--

CREATE TABLE `user_sessions` (
  `id` varchar(128) NOT NULL,
  `user_id` int(11) NOT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` text NOT NULL,
  `last_activity` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `expires_at` timestamp NOT NULL DEFAULT (current_timestamp() + interval 24 hour),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure for view `order_summary`
--
DROP TABLE IF EXISTS `order_summary`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `order_summary`  AS SELECT `o`.`id` AS `id`, `o`.`order_number` AS `order_number`, `o`.`user_id` AS `user_id`, `u`.`name` AS `customer_name`, `u`.`email` AS `customer_email`, `o`.`status` AS `status`, `o`.`total` AS `total`, `o`.`order_type` AS `order_type`, `o`.`payment_status` AS `payment_status`, `o`.`created_at` AS `created_at`, count(`oi`.`id`) AS `item_count` FROM ((`orders` `o` join `users` `u` on(`o`.`user_id` = `u`.`id`)) left join `order_items` `oi` on(`o`.`id` = `oi`.`order_id`)) GROUP BY `o`.`id`, `o`.`order_number`, `o`.`user_id`, `u`.`name`, `u`.`email`, `o`.`status`, `o`.`total`, `o`.`order_type`, `o`.`payment_status`, `o`.`created_at` ;

-- --------------------------------------------------------

--
-- Structure for view `product_summary`
--
DROP TABLE IF EXISTS `product_summary`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `product_summary`  AS SELECT `p`.`id` AS `id`, `p`.`name` AS `name`, `p`.`description` AS `description`, `p`.`price` AS `price`, `p`.`category` AS `category`, `c`.`name` AS `category_name`, `p`.`image_url` AS `image_url`, `p`.`stock` AS `stock`, `p`.`featured` AS `featured`, `p`.`rating` AS `rating`, `p`.`review_count` AS `review_count`, `p`.`sales_count` AS `sales_count`, `p`.`active` AS `active`, `p`.`created_at` AS `created_at` FROM (`products` `p` left join `categories` `c` on(`p`.`category_id` = `c`.`id`)) WHERE `p`.`active` = 1 ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `admin_activity_log`
--
ALTER TABLE `admin_activity_log`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_admin_id` (`admin_id`),
  ADD KEY `idx_action` (`action`),
  ADD KEY `idx_resource` (`resource_type`,`resource_id`),
  ADD KEY `idx_created_at` (`created_at`);

--
-- Indexes for table `cart`
--
ALTER TABLE `cart`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_user_product` (`user_id`,`product_id`),
  ADD KEY `product_id` (`product_id`),
  ADD KEY `idx_user_id` (`user_id`);

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `slug` (`slug`),
  ADD KEY `idx_slug` (`slug`),
  ADD KEY `idx_active` (`active`),
  ADD KEY `idx_sort_order` (`sort_order`);

--
-- Indexes for table `coupons`
--
ALTER TABLE `coupons`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `code` (`code`),
  ADD KEY `idx_code` (`code`),
  ADD KEY `idx_active` (`active`),
  ADD KEY `idx_valid_dates` (`valid_from`,`valid_until`);

--
-- Indexes for table `coupon_usage`
--
ALTER TABLE `coupon_usage`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_coupon_id` (`coupon_id`),
  ADD KEY `idx_user_id` (`user_id`),
  ADD KEY `idx_order_id` (`order_id`);

--
-- Indexes for table `loyalty_points`
--
ALTER TABLE `loyalty_points`
  ADD PRIMARY KEY (`id`),
  ADD KEY `order_id` (`order_id`),
  ADD KEY `idx_user_id` (`user_id`),
  ADD KEY `idx_type` (`type`),
  ADD KEY `idx_expires_at` (`expires_at`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `order_number` (`order_number`),
  ADD KEY `idx_user_id` (`user_id`),
  ADD KEY `idx_order_number` (`order_number`),
  ADD KEY `idx_status` (`status`),
  ADD KEY `idx_order_type` (`order_type`),
  ADD KEY `idx_payment_status` (`payment_status`),
  ADD KEY `idx_created_at` (`created_at`),
  ADD KEY `idx_total` (`total`),
  ADD KEY `idx_orders_created_status` (`created_at`,`status`);

--
-- Indexes for table `order_items`
--
ALTER TABLE `order_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_order_id` (`order_id`),
  ADD KEY `idx_product_id` (`product_id`),
  ADD KEY `idx_order_items_product_date` (`product_id`,`created_at`);

--
-- Indexes for table `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `sku` (`sku`),
  ADD KEY `category_id` (`category_id`),
  ADD KEY `idx_category` (`category`),
  ADD KEY `idx_price` (`price`),
  ADD KEY `idx_featured` (`featured`),
  ADD KEY `idx_active` (`active`),
  ADD KEY `idx_stock` (`stock`),
  ADD KEY `idx_sku` (`sku`),
  ADD KEY `idx_rating` (`rating`),
  ADD KEY `idx_created_at` (`created_at`),
  ADD KEY `idx_products_category_featured` (`category`,`featured`,`active`);

--
-- Indexes for table `reviews`
--
ALTER TABLE `reviews`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_user_product_review` (`user_id`,`product_id`),
  ADD KEY `order_id` (`order_id`),
  ADD KEY `idx_product_id` (`product_id`),
  ADD KEY `idx_rating` (`rating`),
  ADD KEY `idx_verified_purchase` (`verified_purchase`),
  ADD KEY `idx_active` (`active`);

--
-- Indexes for table `settings`
--
ALTER TABLE `settings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `setting_key` (`setting_key`),
  ADD KEY `idx_setting_key` (`setting_key`),
  ADD KEY `idx_category` (`category`),
  ADD KEY `idx_is_public` (`is_public`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `idx_email` (`email`),
  ADD KEY `idx_role` (`role`),
  ADD KEY `idx_active` (`active`),
  ADD KEY `idx_created_at` (`created_at`);

--
-- Indexes for table `user_sessions`
--
ALTER TABLE `user_sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user_id` (`user_id`),
  ADD KEY `idx_last_activity` (`last_activity`),
  ADD KEY `idx_expires_at` (`expires_at`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `admin_activity_log`
--
ALTER TABLE `admin_activity_log`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `cart`
--
ALTER TABLE `cart`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `coupons`
--
ALTER TABLE `coupons`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `coupon_usage`
--
ALTER TABLE `coupon_usage`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `loyalty_points`
--
ALTER TABLE `loyalty_points`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `order_items`
--
ALTER TABLE `order_items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT for table `products`
--
ALTER TABLE `products`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=35;

--
-- AUTO_INCREMENT for table `reviews`
--
ALTER TABLE `reviews`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `settings`
--
ALTER TABLE `settings`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `admin_activity_log`
--
ALTER TABLE `admin_activity_log`
  ADD CONSTRAINT `admin_activity_log_ibfk_1` FOREIGN KEY (`admin_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `cart`
--
ALTER TABLE `cart`
  ADD CONSTRAINT `cart_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `cart_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `coupon_usage`
--
ALTER TABLE `coupon_usage`
  ADD CONSTRAINT `coupon_usage_ibfk_1` FOREIGN KEY (`coupon_id`) REFERENCES `coupons` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `coupon_usage_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `coupon_usage_ibfk_3` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `loyalty_points`
--
ALTER TABLE `loyalty_points`
  ADD CONSTRAINT `loyalty_points_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `loyalty_points_ibfk_2` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `order_items`
--
ALTER TABLE `order_items`
  ADD CONSTRAINT `order_items_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `order_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `products`
--
ALTER TABLE `products`
  ADD CONSTRAINT `products_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `reviews`
--
ALTER TABLE `reviews`
  ADD CONSTRAINT `reviews_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `reviews_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `reviews_ibfk_3` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `user_sessions`
--
ALTER TABLE `user_sessions`
  ADD CONSTRAINT `user_sessions_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
