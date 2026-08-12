# ☕ Coffee Shop - Premium Coffee & Pastries

<div align="center">

![Coffee Shop Banner](https://img.shields.io/badge/Coffee%20Shop-Premium%20Experience-8B4513?style=for-the-badge&logo=buymeacoffee&logoColor=white)
![PHP](https://img.shields.io/badge/PHP-777BB4?style=for-the-badge&logo=php&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![HTML5](https://img.shields.io/badge/HTML5-E34F26?style=for-the-badge&logo=html5&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-F7DF1E?style=for-the-badge&logo=javascript&logoColor=black)

### *Your Daily Dose of Happiness in a Cup* ☕

[Features](#-features) • [Installation](#-installation) • [Usage](#-usage) • [Database](#-database) • [Technologies](#-technologies)

</div>

---

## 📖 About

**Coffee Shop** is a full-stack web application designed for managing a modern coffee shop business. This elegant e-commerce platform allows customers to browse premium coffee selections, place orders, and manage their shopping cart, while providing administrators with powerful tools to manage products, track orders, and oversee the entire operation.

### 🎯 Purpose

Built with passion for coffee lovers and business owners alike, this application streamlines the coffee shop experience from browsing to checkout, making it perfect for:
- Local coffee shops wanting to establish an online presence
- Educational projects demonstrating full-stack web development
- Entrepreneurs testing their coffee business ideas
- Developers learning e-commerce fundamentals

---

## ✨ Features

### 👥 Customer Features
- **🏠 Home Page**: Beautiful landing page showcasing your coffee shop's ambiance
- **🛍️ Product Catalog**: Browse through premium coffee and pastry selections
- **🔍 Product Details**: View detailed information about each product
- **🛒 Shopping Cart**: Add, update, and remove items with ease
- **💳 Secure Checkout**: Complete orders with secure payment processing
- **👤 User Authentication**: Register and login to manage your orders
- **📊 Dashboard**: View order history and account details

### 🔐 Admin Features
- **📦 Product Management**: Add, edit, and delete products
- **📸 Image Upload**: Upload product images with ease
- **📋 Order Management**: View and process customer orders
- **👨‍💼 Admin Dashboard**: Comprehensive overview of shop operations
- **👥 User Management**: Monitor and manage customer accounts

### 🔒 Security Features
- Password hashing with PHP's `password_hash()`
- Session-based authentication
- SQL injection protection via prepared statements
- XSS protection
- Role-based access control (Customer/Admin)

---

## 🚀 Installation

### Prerequisites

Before you begin, ensure you have the following installed:
- [XAMPP](https://www.apachefriends.org/) (includes Apache, MySQL, and PHP)
- Web browser (Chrome, Firefox, Safari, or Edge)
- Git (optional, for cloning)

### Step-by-Step Setup

1. **Clone or Download the Repository**
   ```bash
   cd C:\xampp\htdocs
   git clone https://github.com/k-mohan-7/coffe_shop.git coffee_shop
   ```
   
   Or download and extract the ZIP file to `C:\xampp\htdocs\coffee_shop`

2. **Start XAMPP Services**
   - Open XAMPP Control Panel
   - Start **Apache** and **MySQL** services
   - Ensure both services are running (green indicator)

3. **Create the Database**
   
   **Option A: Using phpMyAdmin (Recommended)**
   - Navigate to `http://localhost/phpmyadmin`
   - Click on "SQL" tab
   - Copy the contents of `database/schema.sql`
   - Paste and click "Go"
   
   **Option B: Using MySQL Command Line**
   ```bash
   mysql -u root -p < database/schema.sql
   ```

4. **Configure Database Connection**
   - Open `backend/config.php`
   - Verify database settings (default XAMPP settings should work):
     ```php
     define('DB_HOST', 'localhost');
     define('DB_NAME', 'coffee_shop');
     define('DB_USER', 'root');
     define('DB_PASS', '');
     ```

5. **Initialize Admin Account (Optional)**
   - Run `database/init_admin.sql` to create default admin
   - Default admin credentials:
     - **Email**: `admin@coffeeshop.com`
     - **Password**: `admin123`
   - ⚠️ **Change this password immediately in production!**

6. **Load Sample Data (Optional)**
   - Run `database/sample_data.sql` for demo products and data

7. **Access the Application**
   - Open your browser and navigate to:
     - **Customer Site**: `http://localhost/coffee_shop/frontend/index.html`
     - **Login**: `http://localhost/coffee_shop/frontend/login.html`
     - **Admin Panel**: `http://localhost/coffee_shop/frontend/admin-products.html`

---

## 🖥️ Usage

### For Customers

1. **Browse Products**
   - Visit the home page
   - Navigate to the products page
   - Click on any product for details

2. **Register/Login**
   - Click "Login" in the navigation
   - Create a new account or sign in
   - Access your personal dashboard

3. **Shopping**
   - Add products to cart
   - Review your cart
   - Proceed to checkout
   - Complete your order

### For Administrators

1. **Login as Admin**
   - Use admin credentials
   - Access the admin dashboard

2. **Manage Products**
   - Add new products with images
   - Edit existing product details
   - Update prices and inventory
   - Delete discontinued items

3. **Process Orders**
   - View all customer orders
   - Update order status
   - Track order history

---

## 🗄️ Database

### Database Schema Overview

The application uses a MySQL database (`coffee_shop`) with the following tables:

#### **users**
Stores customer and admin account information
- `id`, `name`, `email`, `password_hash`
- `role` (customer/admin)
- `phone`, `address`, `city`, `state`, `zip_code`
- Timestamps for account tracking

#### **categories**
Product categorization (Coffee, Pastries, Beverages, etc.)
- `id`, `name`, `slug`, `description`
- `image_url`, `display_order`

#### **products**
Complete product catalog
- `id`, `name`, `description`, `price`
- `category_id`, `image_url`, `stock_quantity`
- `active` status and metadata

#### **orders**
Customer order records
- `id`, `user_id`, `order_number`
- `status` (pending/processing/completed/cancelled)
- `total_amount`, `payment_method`, `payment_status`
- Shipping and billing information

#### **order_items**
Individual items in each order
- Links orders to products
- Quantity and price snapshot

#### **cart**
Temporary shopping cart storage
- `user_id`, `product_id`, `quantity`
- Session-based cart management

---

## 🛠️ Technologies

### Backend
- **PHP 7.4+**: Server-side scripting
- **MySQL 8.0+**: Relational database management
- **PDO**: Database abstraction layer
- **Session Management**: User authentication

### Frontend
- **HTML5**: Semantic markup
- **CSS3**: Custom styling with gradients and animations
- **JavaScript (Vanilla)**: Client-side interactivity
- **Fetch API**: Asynchronous HTTP requests

### Development Environment
- **XAMPP**: Cross-platform web server solution
- **Apache**: HTTP server
- **phpMyAdmin**: Database administration

---

## 📁 Project Structure

```
coffee_shop/
│
├── backend/                 # PHP backend files
│   ├── admin.php           # Admin operations
│   ├── cart.php            # Cart management API
│   ├── config.php          # Database configuration
│   ├── login.php           # Authentication endpoint
│   ├── logout.php          # Session termination
│   ├── orders.php          # Order processing
│   ├── products.php        # Product CRUD operations
│   ├── register.php        # User registration
│   ├── test_db.php         # Database connection test
│   └── upload.php          # Image upload handler
│
├── frontend/               # HTML frontend files
│   ├── index.html          # Landing page
│   ├── products.html       # Product catalog
│   ├── cart.html           # Shopping cart
│   ├── checkout.html       # Checkout process
│   ├── login.html          # Login page
│   ├── register.html       # Registration page
│   ├── dashboard.html      # User dashboard
│   ├── admin-products.html # Admin product management
│   └── ...
│
├── database/               # SQL scripts
│   ├── schema.sql          # Complete database schema
│   ├── init_admin.sql      # Admin account setup
│   └── sample_data.sql     # Demo data
│
└── README.md              # This file
```

---

## 🔐 Security Considerations

⚠️ **Important**: This application is designed for development and educational purposes.

Before deploying to production:

1. **Change Default Credentials**: Update admin password
2. **Enable HTTPS**: Use SSL/TLS certificates
3. **Environment Variables**: Move sensitive config to `.env` files
4. **Input Validation**: Enhance server-side validation
5. **CSRF Protection**: Implement CSRF tokens
6. **Rate Limiting**: Add API rate limiting
7. **File Upload Security**: Validate file types and sizes
8. **Database Security**: Use strong passwords and restricted privileges

---

## 🐛 Troubleshooting

### Database Connection Issues
- Verify XAMPP MySQL is running
- Check `config.php` settings
- Ensure database exists: `SHOW DATABASES;`

### 404 Errors
- Confirm file paths match your XAMPP installation
- Check Apache is running
- Verify `htdocs` folder location

### Login Issues
- Clear browser cookies and cache
- Verify user exists in database
- Check session configuration in PHP

### Image Upload Problems
- Ensure `uploads/` folder exists and is writable
- Check PHP `upload_max_filesize` and `post_max_size`
- Verify file permissions

---

## 📝 License

This project is open source and available for educational purposes.

---

## 👨‍💻 Developer

**K Mohan**
- GitHub: [@k-mohan-7](https://github.com/k-mohan-7)

---

## 🙏 Acknowledgments

- Coffee lovers worldwide for inspiration ☕
- The PHP and MySQL communities
- XAMPP team for the amazing development environment

---

<div align="center">

### ⭐ Star this repository if you found it helpful!

**Made with ❤️ and ☕ by K Mohan**

</div>
