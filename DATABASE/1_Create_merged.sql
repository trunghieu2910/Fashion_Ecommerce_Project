USE master;
GO

-- =============================================
-- 1. LÀM SẠCH DATABASE CŨ (NẾU CÓ)
-- =============================================
IF EXISTS (SELECT * FROM sys.databases WHERE name = 'Fashion')
BEGIN
    ALTER DATABASE Fashion SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE Fashion;
END
GO

-- =============================================
-- 2. TẠO DATABASE MỚI
-- =============================================
CREATE DATABASE Fashion;
GO
USE [Fashion];
GO

-- =============================================
-- 3. TẠO CÁC BẢNG (TABLES)
-- =============================================

CREATE TABLE Roles (
    id INT PRIMARY KEY IDENTITY(1,1),
    role_name NVARCHAR(50) NOT NULL
);

CREATE TABLE Categories (
    id INT PRIMARY KEY IDENTITY(1,1),
    name NVARCHAR(100) NOT NULL,
    parent_id INT NULL 
);

CREATE TABLE Users (
    id INT PRIMARY KEY IDENTITY(1,1),
    username VARCHAR(50) NOT NULL,
    password VARCHAR(255) NOT NULL,
    full_name NVARCHAR(100) NOT NULL,
    phone VARCHAR(10),
    email VARCHAR(255),
    status INT DEFAULT 1, 
    role_id INT NOT NULL
);

CREATE TABLE Addresses (
    id INT PRIMARY KEY IDENTITY(1,1),
    user_id INT NOT NULL,
    street NVARCHAR(255) NOT NULL,
    district NVARCHAR(100) NOT NULL,
    city NVARCHAR(100) NOT NULL,
    is_default BIT DEFAULT 0
);

-- Bảng PRODUCTS
CREATE TABLE Products (
    id INT PRIMARY KEY IDENTITY(1,1),
    name NVARCHAR(255) NOT NULL,
    description NVARCHAR(MAX),
    category_id INT NOT NULL,
    base_price BIGINT NOT NULL, 
    thumbnail NVARCHAR(255), 
    status INT DEFAULT 1
);

CREATE TABLE Sizes (
    id INT PRIMARY KEY IDENTITY(1,1),
    size_name NVARCHAR(20) NOT NULL
);

CREATE TABLE Colors (
    id INT PRIMARY KEY IDENTITY(1,1),
    color_name NVARCHAR(50) NOT NULL
);

-- Bảng PRODUCTVARIANTS
CREATE TABLE ProductVariants (
    id INT PRIMARY KEY IDENTITY(1,1),
    product_id INT NOT NULL,
    size_id INT NOT NULL,
    color_id INT NOT NULL,
    price BIGINT NOT NULL, 
    stock INT NOT NULL DEFAULT 0,
    image_url NVARCHAR(MAX)
);



CREATE TABLE ShoppingCarts (
    id INT PRIMARY KEY IDENTITY(1,1),
    user_id INT NOT NULL,
    created_at DATETIME DEFAULT GETDATE()
);

CREATE TABLE CartItems (
    id INT PRIMARY KEY IDENTITY(1,1),
    cart_id INT NOT NULL,
    variant_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1
);

-- Bảng ORDERS
CREATE TABLE Orders (
    id INT PRIMARY KEY IDENTITY(1,1),
    user_id INT NOT NULL,
    checkout_request_token VARCHAR(64) NULL,
    shipping_name NVARCHAR(100) NOT NULL,
    shipping_phone VARCHAR(20) NOT NULL,
    shipping_street NVARCHAR(255),
    shipping_district NVARCHAR(100),
    shipping_city NVARCHAR(100),
    order_date DATETIME DEFAULT GETDATE(),
    total_amount BIGINT NOT NULL, 
    
    tracking_number VARCHAR(50) NULL,
    carrier_name NVARCHAR(50) NULL,

    shipping_status NVARCHAR(50) DEFAULT N'PENDING',
    payment_status NVARCHAR(50) DEFAULT N'UNPAID',
    payment_method NVARCHAR(50)
);

-- Bảng ORDERITEMS
CREATE TABLE OrderItems (
    id INT PRIMARY KEY IDENTITY(1,1),
    order_id INT NOT NULL,
    variant_id INT NOT NULL,
    quantity INT NOT NULL,
    price_at_purchase BIGINT NOT NULL 
);

CREATE TABLE SystemLogs (
    id INT PRIMARY KEY IDENTITY(1,1),
    user_id INT NULL,
    action NVARCHAR(255) NOT NULL,
    created_at DATETIME DEFAULT GETDATE()
);
GO