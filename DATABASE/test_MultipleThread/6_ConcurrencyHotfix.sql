USE [Fashion];
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

IF COL_LENGTH('Orders', 'checkout_request_token') IS NULL
BEGIN
    ALTER TABLE Orders
    ADD checkout_request_token VARCHAR(64) NULL;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'UQ_Orders_CheckoutRequestToken'
      AND object_id = OBJECT_ID('Orders')
)
BEGIN
    CREATE UNIQUE NONCLUSTERED INDEX UQ_Orders_CheckoutRequestToken
    ON Orders(checkout_request_token)
    WHERE checkout_request_token IS NOT NULL;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'UQ_Addresses_DefaultPerUser'
      AND object_id = OBJECT_ID('Addresses')
)
BEGIN
    CREATE UNIQUE NONCLUSTERED INDEX UQ_Addresses_DefaultPerUser
    ON Addresses(user_id)
    WHERE is_default = 1;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_Addresses_User_Default'
      AND object_id = OBJECT_ID('Addresses')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_Addresses_User_Default
    ON Addresses(user_id, is_default, id);
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_ShoppingCarts_User'
      AND object_id = OBJECT_ID('ShoppingCarts')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_ShoppingCarts_User
    ON ShoppingCarts(user_id, id);
END
GO

IF OBJECT_ID('PlaceOrder', 'P') IS NULL
BEGIN
    EXEC('CREATE PROCEDURE PlaceOrder AS BEGIN SET NOCOUNT ON; END');
END
GO

ALTER PROCEDURE PlaceOrder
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
        END;

        INSERT INTO Orders (
            user_id,
            checkout_request_token,
            total_amount,
            shipping_status,
            payment_status,
            shipping_name,
            shipping_phone,
            shipping_street
        )
        VALUES (
            @user_id,
            @checkout_request_token,
            @total_amount,
            N'PENDING',
            N'UNPAID',
            @shipping_name,
            @shipping_phone,
            @shipping_address
        );

        DECLARE @order_id INT = SCOPE_IDENTITY();

        INSERT INTO OrderItems (order_id, variant_id, quantity, price_at_purchase)
        SELECT @order_id, variant_id, quantity, price
        FROM @order_items;

        UPDATE pv
        SET pv.stock = pv.stock - oi.quantity
        FROM ProductVariants pv
        INNER JOIN @order_items oi ON pv.id = oi.variant_id
        WHERE pv.stock >= oi.quantity;

        IF @@ROWCOUNT <> (SELECT COUNT(1) FROM @order_items)
        BEGIN
            THROW 51001, 'Khong du ton kho de dat hang.', 1;
        END;

        INSERT INTO SystemLogs (user_id, action, created_at)
        VALUES (@user_id, CONCAT('PlaceOrder OrderID: ', @order_id, ' - Name: ', @shipping_name), GETDATE());

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

IF OBJECT_ID('SetDefaultAddress', 'P') IS NULL
BEGIN
    EXEC('CREATE PROCEDURE SetDefaultAddress AS BEGIN SET NOCOUNT ON; END');
END
GO

ALTER PROCEDURE SetDefaultAddress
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
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

SELECT
    COL_LENGTH('Orders', 'checkout_request_token') AS has_token_col,
    (SELECT COUNT(*) FROM sys.indexes WHERE name = 'UQ_Orders_CheckoutRequestToken') AS has_order_token_index,
    (SELECT COUNT(*) FROM sys.indexes WHERE name = 'UQ_Addresses_DefaultPerUser') AS has_default_addr_index,
    (SELECT COUNT(*) FROM sys.procedures WHERE name = 'PlaceOrder') AS has_placeorder_proc,
    (SELECT COUNT(*) FROM sys.procedures WHERE name = 'SetDefaultAddress') AS has_setdefault_proc;
GO
