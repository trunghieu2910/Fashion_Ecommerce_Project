USE [Fashion];
GO

IF COL_LENGTH('Orders', 'checkout_request_token') IS NULL
BEGIN
    ALTER TABLE Orders
    ADD checkout_request_token VARCHAR(64) NULL;
END
GO

-- =============================================
-- 1. KHÓA NGOẠI (FOREIGN KEYS) - QUAN HỆ BẢNG
-- =============================================

-- Liên kết danh mục cha - con (đệ quy)
ALTER TABLE Categories
ADD CONSTRAINT FK_Categories_Parent
    FOREIGN KEY (parent_id) REFERENCES Categories(id);

ALTER TABLE Users
ADD CONSTRAINT FK_Users_Roles
    FOREIGN KEY (role_id) REFERENCES Roles(id);

ALTER TABLE Addresses
ADD CONSTRAINT FK_Addresses_Users
    FOREIGN KEY (user_id) REFERENCES Users(id);

ALTER TABLE Products
ADD CONSTRAINT FK_Products_Categories
    FOREIGN KEY (category_id) REFERENCES Categories(id);

-- Biến thể thuộc Product nào (Xóa Product -> Xóa luôn Biến thể)
ALTER TABLE ProductVariants
ADD CONSTRAINT FK_Variants_Products
    FOREIGN KEY (product_id) REFERENCES Products(id)
    ON DELETE CASCADE;

-- [SỬA THÊM] Liên kết Biến thể với Size
ALTER TABLE ProductVariants
ADD CONSTRAINT FK_Variants_Sizes
    FOREIGN KEY (size_id) REFERENCES Sizes(id);

-- [SỬA THÊM] Liên kết Biến thể với Color
ALTER TABLE ProductVariants
ADD CONSTRAINT FK_Variants_Colors
    FOREIGN KEY (color_id) REFERENCES Colors(id);


ALTER TABLE ShoppingCarts
ADD CONSTRAINT FK_Carts_Users
    FOREIGN KEY (user_id) REFERENCES Users(id);

-- Item trong giỏ thuộc Giỏ hàng nào (Xóa Giỏ -> Xóa Item)
ALTER TABLE CartItems
ADD CONSTRAINT FK_CartItems_Cart
    FOREIGN KEY (cart_id) REFERENCES ShoppingCarts(id)
    ON DELETE CASCADE;

ALTER TABLE CartItems
ADD CONSTRAINT FK_CartItems_Variant
    FOREIGN KEY (variant_id) REFERENCES ProductVariants(id);

ALTER TABLE Orders
ADD CONSTRAINT FK_Orders_Users
    FOREIGN KEY (user_id) REFERENCES Users(id);

ALTER TABLE OrderItems
ADD CONSTRAINT FK_OrderItems_Order
    FOREIGN KEY (order_id) REFERENCES Orders(id);

ALTER TABLE OrderItems
ADD CONSTRAINT FK_OrderItems_Variant
    FOREIGN KEY (variant_id) REFERENCES ProductVariants(id);

ALTER TABLE SystemLogs
ADD CONSTRAINT FK_SystemLogs_Users
    FOREIGN KEY (user_id) REFERENCES Users(id);


-- =============================================
-- 2. UNIQUE CONSTRAINTS - CHỐNG TRÙNG LẶP
-- =============================================

-- Tên đăng nhập là duy nhất
ALTER TABLE Users
ADD CONSTRAINT UQ_Users_Username
    UNIQUE(username);

-- Mã SKU không được trùng giữa các sản phẩm (nếu có nhập)
--ALTER TABLE ProductVariants
--ADD CONSTRAINT UQ_Variants_SKU
--    UNIQUE(sku);

-- Không cho phép trùng lặp biến thể (ĐÃ SỬA LẠI THÀNH size_id VÀ color_id)
ALTER TABLE ProductVariants
ADD CONSTRAINT UQ_Variant_Attribute
    UNIQUE(product_id, size_id, color_id);

-- Mỗi User chỉ có tối đa 1 Giỏ hàng
ALTER TABLE ShoppingCarts
ADD CONSTRAINT UQ_Carts_User
    UNIQUE(user_id);

-- Trong 1 giỏ hàng, 1 sản phẩm chỉ xuất hiện 1 dòng (nếu thêm nữa thì tăng quantity)
ALTER TABLE CartItems
ADD CONSTRAINT UQ_Cart_Item
    UNIQUE(cart_id, variant_id);

-- Số điện thoại là duy nhất (Cho phép NULL, nhưng nếu nhập thì không được trùng)
-- Lưu ý: Cú pháp này dùng Filtered Index (Tối ưu hơn Unique Constraint thường)
CREATE UNIQUE NONCLUSTERED INDEX UQ_Users_Phone 
ON Users(phone) 
WHERE phone IS NOT NULL;

-- Mỗi request checkout token chỉ được tạo 1 đơn (hỗ trợ idempotency)
CREATE UNIQUE NONCLUSTERED INDEX UQ_Orders_CheckoutRequestToken
ON Orders(checkout_request_token)
WHERE checkout_request_token IS NOT NULL;

-- Mỗi user chỉ có duy nhất 1 địa chỉ mặc định tại một thời điểm
CREATE UNIQUE NONCLUSTERED INDEX UQ_Addresses_DefaultPerUser
ON Addresses(user_id)
WHERE is_default = 1;

-- Chỉ mục hỗ trợ truy vấn/khóa theo user khi thao tác địa chỉ và giỏ hàng
CREATE NONCLUSTERED INDEX IX_Addresses_User_Default
ON Addresses(user_id, is_default, id);

CREATE NONCLUSTERED INDEX IX_ShoppingCarts_User
ON ShoppingCarts(user_id, id);


-- Email là duy nhất (Chống đăng ký trùng tài khoản)
ALTER TABLE Users
ADD CONSTRAINT UQ_Users_Email
    UNIQUE(email);


-- =============================================
-- 3. CHECK CONSTRAINTS - ĐẢM BẢO LOGIC DỮ LIỆU
-- =============================================

-- Giá bán gốc không được âm
ALTER TABLE Products
ADD CONSTRAINT CK_Products_BasePrice
    CHECK (base_price >= 0);

-- Giá biến thể không được âm
ALTER TABLE ProductVariants
ADD CONSTRAINT CK_Variants_Price
    CHECK (price >= 0);

-- Tồn kho biến thể không được âm
ALTER TABLE ProductVariants
ADD CONSTRAINT CK_Variants_Stock
    CHECK (stock >= 0);

-- Số lượng trong giỏ hàng phải > 0
ALTER TABLE CartItems
ADD CONSTRAINT CK_CartItems_Quantity
    CHECK (quantity > 0);

-- Số lượng mua trong đơn hàng phải > 0
ALTER TABLE OrderItems
ADD CONSTRAINT CK_OrderItems_Quantity
    CHECK (quantity > 0);

-- Giá lúc mua không được âm (trường hợp Free vẫn là 0)
ALTER TABLE OrderItems
ADD CONSTRAINT CK_OrderItems_Price
    CHECK (price_at_purchase >= 0);

-- Tổng tiền đơn hàng không được âm
ALTER TABLE Orders
ADD CONSTRAINT CK_Orders_Total
    CHECK (total_amount >= 0);

-- [MỚI] Ràng buộc trạng thái User (Chỉ 0: Khóa, 1: Hoạt động)
ALTER TABLE Users
ADD CONSTRAINT CK_Users_Status
    CHECK (status IN (0, 1));

-- [MỚI] Ràng buộc trạng thái Sản phẩm (Chỉ 0: Ẩn, 1: Hiện)
ALTER TABLE Products
ADD CONSTRAINT CK_Products_Status
    CHECK (status IN (0, 1));

-- [MỚI] Ngày tạo đơn không được lớn hơn thời điểm hiện tại (Chặn lỗi ngày giờ hệ thống)
ALTER TABLE Orders
ADD CONSTRAINT CK_Orders_Date
    CHECK (order_date <= GETDATE());

-- Trạng thái giao hàng dùng trong web hiện tại
ALTER TABLE Orders
ADD CONSTRAINT CK_Orders_ShippingStatus 
CHECK (shipping_status IN (
    N'PENDING', N'PROCESSING', N'SHIPPED', N'DELIVERED', N'CANCELLED', N'RETURNED'
));
GO