    USE Fashion;
GO

-- ===============================================================
-- 1. TẠO TYPE CHO GIỎ HÀNG 
-- ===============================================================
IF EXISTS (SELECT * FROM sys.types WHERE is_table_type = 1 AND name = 'OrderItemTVP')
    DROP TYPE OrderItemTVP;
GO
CREATE TYPE OrderItemTVP AS TABLE (
    variant_id INT,
    quantity INT,
    price BIGINT
);
GO

-- ===============================================================
-- 2. STORED PROCEDURES 
-- ===============================================================

-- 2.1 Thủ tục đặt hàng PlaceOrder
IF OBJECT_ID('PlaceOrder', 'P') IS NOT NULL DROP PROCEDURE PlaceOrder;
GO
CREATE PROCEDURE PlaceOrder
    @user_id INT,
    @checkout_request_token VARCHAR(64) = NULL,
    @shipping_name NVARCHAR(100),
    @shipping_phone VARCHAR(20),
    @shipping_address NVARCHAR(500),
    @order_items OrderItemTVP READONLY,
    @total_amount BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

                -- Idempotency: nếu token đã tồn tại thì trả lại order cũ và thoát
                IF @checkout_request_token IS NOT NULL
                     AND EXISTS (
                             SELECT 1
                             FROM Orders
                             WHERE checkout_request_token = @checkout_request_token
                                 AND user_id = @user_id
                     )
                BEGIN
                        SELECT TOP 1 id AS order_id
                        FROM Orders
                        WHERE checkout_request_token = @checkout_request_token
                            AND user_id = @user_id
                        ORDER BY id DESC;

                        COMMIT TRANSACTION;
                        RETURN;
                END

        -- 1. Tạo đơn hàng 
                INSERT INTO Orders (user_id, checkout_request_token, total_amount, shipping_status, payment_status, shipping_name, shipping_phone, shipping_street)
                VALUES (@user_id, @checkout_request_token, @total_amount, N'PENDING', N'UNPAID', @shipping_name, @shipping_phone, @shipping_address);
        
        DECLARE @order_id INT = SCOPE_IDENTITY();

        -- 2. Thêm chi tiết đơn hàng 
        INSERT INTO OrderItems (order_id, variant_id, quantity, price_at_purchase)
        SELECT @order_id, variant_id, quantity, price FROM @order_items;

        -- 3. Trừ kho theo kiểu atomic: chỉ trừ khi còn đủ hàng
        UPDATE pv
        SET pv.stock = pv.stock - oi.quantity
        FROM ProductVariants pv
        INNER JOIN @order_items oi ON pv.id = oi.variant_id
        WHERE pv.stock >= oi.quantity;

        IF @@ROWCOUNT <> (SELECT COUNT(1) FROM @order_items)
        BEGIN
            THROW 51001, 'Khong du ton kho de dat hang.', 1;
        END;

        -- 4. Ghi log chi tiết 
        INSERT INTO SystemLogs (user_id, action, created_at)
        VALUES (@user_id, CONCAT('PlaceOrder OrderID: ', @order_id, ' - Name: ', @shipping_name), GETDATE());

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- 2.2 Thủ tục ghi Log 
IF OBJECT_ID('WriteSystemLog', 'P') IS NOT NULL DROP PROCEDURE WriteSystemLog;
GO
CREATE PROCEDURE WriteSystemLog
    @user_id INT,
    @action NVARCHAR(255),
    @log_details NVARCHAR(1000)
AS
BEGIN
    INSERT INTO SystemLogs (user_id, action, created_at)
    VALUES (@user_id, CONCAT(@action, ' - ', @log_details), GETDATE());
END
GO

-- 2.3 Đặt địa chỉ mặc định an toàn trong transaction
IF OBJECT_ID('SetDefaultAddress', 'P') IS NOT NULL DROP PROCEDURE SetDefaultAddress;
GO
CREATE PROCEDURE SetDefaultAddress
    @user_id INT,
    @address_id INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (
            SELECT 1
            FROM Addresses WITH (UPDLOCK, HOLDLOCK)
            WHERE id = @address_id AND user_id = @user_id
        )
        BEGIN
            THROW 51002, 'Dia chi khong ton tai hoac khong thuoc user.', 1;
        END;

        UPDATE Addresses
        SET is_default = CASE WHEN id = @address_id THEN 1 ELSE 0 END
        WHERE user_id = @user_id;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO