USE ECommerceDB;
GO

CREATE OR ALTER TRIGGER trg_Products_UpdateStockStatus
ON Products
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM inserted)
        RETURN;

    UPDATE p
    SET
        p.Status = CASE
            WHEN i.Quantity = 0 THEN N'OUT_OF_STOCK'
            ELSE N'IN_STOCK'
        END,
        p.UpdatedAt = SYSUTCDATETIME()
    FROM Products p
    INNER JOIN inserted i ON p.Id = i.Id
    WHERE p.Status <> CASE
            WHEN i.Quantity = 0 THEN N'OUT_OF_STOCK'
            ELSE N'IN_STOCK'
        END;
END;
GO