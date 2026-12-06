USE ECommerceDB;
GO

-- 1. Roles
INSERT INTO Roles (Name) VALUES
    (N'ADMIN'),
    (N'VENDOR'),
    (N'CUSTOMER');
GO

-- 2. Users (placeholder BCrypt hashes — never store plain-text passwords)
INSERT INTO Users (Username, Email, PasswordHash, RoleId) VALUES
    (N'admin1',    N'admin@ecommerce.local',    N'$2a$10$REPLACE_WITH_REAL_BCRYPT_HASH_ADMIN000000000000000000000', 1),
    (N'vendor1',   N'vendor1@techgear.local',   N'$2a$10$REPLACE_WITH_REAL_BCRYPT_HASH_VENDOR10000000000000000000', 2),
    (N'vendor2',   N'vendor2@homeoffice.local', N'$2a$10$REPLACE_WITH_REAL_BCRYPT_HASH_VENDOR20000000000000000000', 2),
    (N'customer1', N'alice@example.local',      N'$2a$10$REPLACE_WITH_REAL_BCRYPT_HASH_CUST1000000000000000000000', 3),
    (N'customer2', N'bob@example.local',        N'$2a$10$REPLACE_WITH_REAL_BCRYPT_HASH_CUST2000000000000000000000', 3);
GO

-- 3. Vendors
INSERT INTO Vendors (UserId, CompanyName, ContactEmail, Phone, Address) VALUES
    (2, N'TechGear Supplies',  N'sales@techgear.local',   N'514-555-0101', N'100 Rue Sainte-Catherine, Montreal, QC'),
    (3, N'Nordic Home Office', N'orders@homeoffice.local', N'514-555-0102', N'250 Boulevard Rene-Levesque, Montreal, QC');
GO

-- 4. Customers
INSERT INTO Customers (UserId, FirstName, LastName, Email, Phone, ShippingAddress) VALUES
    (4, N'Alice', N'Tremblay', N'alice@example.local', N'514-555-0201', N'4500 Avenue Monkland, Montreal, QC'),
    (5, N'Bob',   N'Gagnon',   N'bob@example.local',   N'514-555-0202', N'1200 Rue Sherbrooke Ouest, Montreal, QC');
GO

-- 5. Categories
INSERT INTO Categories (Name, Description) VALUES
    (N'Electronics', N'Laptops, monitors, and computing hardware'),
    (N'Accessories', N'Keyboards, mice, cables, and hubs'),
    (N'Furniture',   N'Ergonomic chairs and standing desks');
GO

-- 6. Products (trigger will automatically set SKU-HUB-005 to OUT_OF_STOCK)
INSERT INTO Products (VendorId, CategoryId, Name, Description, Sku, Price, Quantity) VALUES
    (1, 1, N'27-inch 4K Monitor',       N'IPS display with USB-C power delivery',       N'SKU-MON-001', 449.99, 10),
    (1, 2, N'Mechanical Keyboard',      N'Tactile switches, compact 75% layout',        N'SKU-KEY-002', 129.50,  3),
    (1, 2, N'Wireless Ergonomic Mouse', N'Rechargeable Bluetooth & 2.4GHz mouse',       N'SKU-MOU-003',  79.99,  1),
    (2, 3, N'Standing Desk Frame',      N'Dual-motor electric height-adjustable frame', N'SKU-DSK-004', 399.00,  5),
    (1, 2, N'USB-C 8-in-1 Hub',         N'HDMI, Ethernet, SD reader, 100W PD',          N'SKU-HUB-005',  59.99,  0);
GO

-- 7. Sample Completed Order + Items + Invoice + Payment
INSERT INTO Orders (CustomerId, OrderNumber, Status, TotalAmount, ShippingAddress) VALUES
    (1, N'ORD-2026-0001', N'PAID', 579.49, N'4500 Avenue Monkland, Montreal, QC');
GO

INSERT INTO OrderItems (OrderId, ProductId, Quantity, UnitPrice, Subtotal) VALUES
    (1, 1, 1, 449.99, 449.99),
    (1, 2, 1, 129.50, 129.50);
GO

INSERT INTO Invoices (OrderId, InvoiceNumber, TotalAmount, Status) VALUES
    (1, N'INV-2026-0001', 579.49, N'PAID');
GO

INSERT INTO Payments (OrderId, PaymentMethod, Amount, Status, TransactionReference) VALUES
    (1, N'CREDIT_CARD', 579.49, N'COMPLETED', N'TXN-CC-20260001');
GO