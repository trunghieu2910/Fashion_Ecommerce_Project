USE [Fashion];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;

SET NOCOUNT ON;

PRINT '=== DIRECT CONCURRENCY TEST START ===';

DECLARE @testUserName VARCHAR(50) = 'concurrency_test_user';
DECLARE @testUserId INT;
DECLARE @token VARCHAR(64) = CONCAT('TC_', REPLACE(CONVERT(VARCHAR(36), NEWID()), '-', ''));
DECLARE @variantId INT;
DECLARE @variantPrice BIGINT;
DECLARE @oldStock INT;
DECLARE @orderCount INT;
DECLARE @defaultCount INT;
DECLARE @placeOrderOk BIT = 0;

BEGIN TRY
    IF EXISTS (SELECT 1 FROM Users WHERE username = @testUserName)
    BEGIN
        SELECT @testUserId = id FROM Users WHERE username = @testUserName;
    END
    ELSE
    BEGIN
        INSERT INTO Users (username, password, full_name, phone, email, status, role_id)
        VALUES (@testUserName, 'x', N'Concurrency Test User', NULL, NULL, 1, 3);

        SET @testUserId = SCOPE_IDENTITY();
    END;

    DELETE FROM Addresses WHERE user_id = @testUserId;

    INSERT INTO Addresses (user_id, street, district, city, is_default)
    VALUES (@testUserId, N'Street A', N'District A', N'City A', 1);

    INSERT INTO Addresses (user_id, street, district, city, is_default)
    VALUES (@testUserId, N'Street B', N'District B', N'City B', 0);

    DECLARE @addrA INT = (SELECT TOP 1 id FROM Addresses WHERE user_id = @testUserId AND street = N'Street A');
    DECLARE @addrB INT = (SELECT TOP 1 id FROM Addresses WHERE user_id = @testUserId AND street = N'Street B');

    EXEC SetDefaultAddress @user_id = @testUserId, @address_id = @addrB;

    SELECT @defaultCount = COUNT(*)
    FROM Addresses
    WHERE user_id = @testUserId AND is_default = 1;

    PRINT CONCAT('TC1 default address count (expect 1): ', @defaultCount);

    BEGIN TRY
        UPDATE Addresses
        SET is_default = 1
        WHERE user_id = @testUserId;
        PRINT 'TC2 forced 2 defaults: FAILED (expected unique-index violation)';
    END TRY
    BEGIN CATCH
        PRINT CONCAT('TC2 forced 2 defaults: PASSED (caught error ', ERROR_NUMBER(), ')');
    END CATCH;

    SELECT TOP 1
        @variantId = id,
        @variantPrice = price,
        @oldStock = stock
    FROM ProductVariants
    WHERE stock >= 1
    ORDER BY id;

    IF @variantId IS NULL
    BEGIN
        PRINT 'TC3/TC4 PlaceOrder skipped: no variant with stock >= 1';
    END
    ELSE
    BEGIN
        DECLARE @items OrderItemTVP;
        INSERT INTO @items (variant_id, quantity, price)
        VALUES (@variantId, 1, @variantPrice);

        EXEC PlaceOrder
            @user_id = @testUserId,
            @checkout_request_token = @token,
            @shipping_name = N'Test Name',
            @shipping_phone = '0900000000',
            @shipping_address = N'Test street',
            @order_items = @items,
            @total_amount = @variantPrice;

        EXEC PlaceOrder
            @user_id = @testUserId,
            @checkout_request_token = @token,
            @shipping_name = N'Test Name',
            @shipping_phone = '0900000000',
            @shipping_address = N'Test street',
            @order_items = @items,
            @total_amount = @variantPrice;

        SELECT @orderCount = COUNT(*)
        FROM Orders
        WHERE user_id = @testUserId
          AND checkout_request_token = @token;

        PRINT CONCAT('TC3 duplicate PlaceOrder with same token order count (expect 1): ', @orderCount);

        DECLARE @newStock INT = (SELECT stock FROM ProductVariants WHERE id = @variantId);
        PRINT CONCAT('TC4 stock delta after duplicate token calls (expect 1): ', (@oldStock - @newStock));

        SET @placeOrderOk = 1;
    END;

    PRINT '=== CLEANUP START ===';

    IF @placeOrderOk = 1
    BEGIN
        DECLARE @createdOrderId INT = (
            SELECT TOP 1 id FROM Orders
            WHERE user_id = @testUserId AND checkout_request_token = @token
            ORDER BY id DESC
        );

        IF @createdOrderId IS NOT NULL
        BEGIN
            DELETE FROM OrderItems WHERE order_id = @createdOrderId;
            DELETE FROM Orders WHERE id = @createdOrderId;
        END;

        IF @variantId IS NOT NULL AND @oldStock IS NOT NULL
        BEGIN
            UPDATE ProductVariants SET stock = @oldStock WHERE id = @variantId;
        END;
    END;

    DELETE FROM Addresses WHERE user_id = @testUserId;

    PRINT '=== DIRECT CONCURRENCY TEST DONE ===';
END TRY
BEGIN CATCH
    PRINT CONCAT('TEST SCRIPT ERROR: ', ERROR_NUMBER(), ' - ', ERROR_MESSAGE());
END CATCH;
GO
