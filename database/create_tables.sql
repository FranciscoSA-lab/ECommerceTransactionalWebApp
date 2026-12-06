USE ECommerceDB;
GO

-- =============================================
-- 1. Roles
-- =============================================
CREATE TABLE Roles (
    Id   BIGINT IDENTITY(1,1) NOT NULL,
    Name NVARCHAR(30)         NOT NULL,

    CONSTRAINT PK_Roles      PRIMARY KEY (Id),
    CONSTRAINT UQ_Roles_Name UNIQUE (Name),
    CONSTRAINT CK_Roles_Name CHECK (Name IN (N'ADMIN', N'VENDOR', N'CUSTOMER'))
);
GO

-- =============================================
-- 2. Users
-- =============================================
CREATE TABLE Users (
    Id           BIGINT IDENTITY(1,1) NOT NULL,
    Username     NVARCHAR(50)         NOT NULL,
    Email        NVARCHAR(150)        NOT NULL,
    PasswordHash NVARCHAR(255)        NOT NULL,
    RoleId       BIGINT               NOT NULL,
    IsActive     BIT                  NOT NULL CONSTRAINT DF_Users_IsActive DEFAULT (1),
    CreatedAt    DATETIME2            NOT NULL CONSTRAINT DF_Users_CreatedAt DEFAULT (SYSUTCDATETIME()),

    CONSTRAINT PK_Users          PRIMARY KEY (Id),
    CONSTRAINT UQ_Users_Username UNIQUE (Username),
    CONSTRAINT UQ_Users_Email    UNIQUE (Email),
    CONSTRAINT FK_Users_Roles    FOREIGN KEY (RoleId) REFERENCES Roles(Id)
);
GO

-- =============================================
-- 3. Vendors
-- =============================================
CREATE TABLE Vendors (
    Id           BIGINT IDENTITY(1,1) NOT NULL,
    UserId       BIGINT               NOT NULL,
    CompanyName  NVARCHAR(150)        NOT NULL,
    ContactEmail NVARCHAR(150)        NOT NULL,
    Phone        NVARCHAR(30)         NULL,
    Address      NVARCHAR(300)        NULL,
    IsActive     BIT                  NOT NULL CONSTRAINT DF_Vendors_IsActive DEFAULT (1),
    CreatedAt    DATETIME2            NOT NULL CONSTRAINT DF_Vendors_CreatedAt DEFAULT (SYSUTCDATETIME()),

    CONSTRAINT PK_Vendors              PRIMARY KEY (Id),
    CONSTRAINT UQ_Vendors_UserId       UNIQUE (UserId),
    CONSTRAINT UQ_Vendors_ContactEmail UNIQUE (ContactEmail),
    CONSTRAINT FK_Vendors_Users        FOREIGN KEY (UserId) REFERENCES Users(Id)
);
GO

-- =============================================
-- 4. Customers
-- =============================================
CREATE TABLE Customers (
    Id              BIGINT IDENTITY(1,1) NOT NULL,
    UserId          BIGINT               NOT NULL,
    FirstName       NVARCHAR(80)         NOT NULL,
    LastName        NVARCHAR(80)         NOT NULL,
    Email           NVARCHAR(150)        NOT NULL,
    Phone           NVARCHAR(30)         NULL,
    ShippingAddress NVARCHAR(300)        NOT NULL,
    CreatedAt       DATETIME2            NOT NULL CONSTRAINT DF_Customers_CreatedAt DEFAULT (SYSUTCDATETIME()),

    CONSTRAINT PK_Customers        PRIMARY KEY (Id),
    CONSTRAINT UQ_Customers_UserId UNIQUE (UserId),
    CONSTRAINT UQ_Customers_Email  UNIQUE (Email),
    CONSTRAINT FK_Customers_Users  FOREIGN KEY (UserId) REFERENCES Users(Id)
);
GO

-- =============================================
-- 5. Categories
-- =============================================
CREATE TABLE Categories (
    Id          BIGINT IDENTITY(1,1) NOT NULL,
    Name        NVARCHAR(100)        NOT NULL,
    Description NVARCHAR(500)        NULL,

    CONSTRAINT PK_Categories      PRIMARY KEY (Id),
    CONSTRAINT UQ_Categories_Name UNIQUE (Name)
);
GO

-- =============================================
-- 6. Products
-- =============================================
CREATE TABLE Products (
    Id          BIGINT IDENTITY(1,1) NOT NULL,
    VendorId    BIGINT               NOT NULL,
    CategoryId  BIGINT               NOT NULL,
    Name        NVARCHAR(150)        NOT NULL,
    Description NVARCHAR(1000)       NULL,
    Sku         NVARCHAR(50)         NOT NULL,
    Price       DECIMAL(12,2)        NOT NULL,
    Quantity    INT                  NOT NULL,
    Status      NVARCHAR(20)         NOT NULL CONSTRAINT DF_Products_Status DEFAULT (N'IN_STOCK'),
    Version     INT                  NOT NULL CONSTRAINT DF_Products_Version DEFAULT (0),
    CreatedAt   DATETIME2            NOT NULL CONSTRAINT DF_Products_CreatedAt DEFAULT (SYSUTCDATETIME()),
    UpdatedAt   DATETIME2            NOT NULL CONSTRAINT DF_Products_UpdatedAt DEFAULT (SYSUTCDATETIME()),

    CONSTRAINT PK_Products            PRIMARY KEY (Id),
    CONSTRAINT UQ_Products_Sku        UNIQUE (Sku),
    CONSTRAINT FK_Products_Vendors    FOREIGN KEY (VendorId) REFERENCES Vendors(Id),
    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryId) REFERENCES Categories(Id),
    CONSTRAINT CK_Products_Price      CHECK (Price > 0),
    CONSTRAINT CK_Products_Quantity   CHECK (Quantity >= 0),
    CONSTRAINT CK_Products_Status     CHECK (Status IN (N'IN_STOCK', N'OUT_OF_STOCK'))
);
GO

-- =============================================
-- 7. Orders
-- =============================================
CREATE TABLE Orders (
    Id              BIGINT IDENTITY(1,1) NOT NULL,
    CustomerId      BIGINT               NOT NULL,
    OrderNumber     NVARCHAR(50)         NOT NULL,
    OrderDate       DATETIME2            NOT NULL CONSTRAINT DF_Orders_OrderDate DEFAULT (SYSUTCDATETIME()),
    Status          NVARCHAR(20)         NOT NULL CONSTRAINT DF_Orders_Status DEFAULT (N'PENDING'),
    TotalAmount     DECIMAL(12,2)        NOT NULL,
    ShippingAddress NVARCHAR(300)        NOT NULL,

    CONSTRAINT PK_Orders             PRIMARY KEY (Id),
    CONSTRAINT UQ_Orders_OrderNumber UNIQUE (OrderNumber),
    CONSTRAINT FK_Orders_Customers   FOREIGN KEY (CustomerId) REFERENCES Customers(Id),
    CONSTRAINT CK_Orders_TotalAmount CHECK (TotalAmount >= 0),
    CONSTRAINT CK_Orders_Status      CHECK (Status IN (N'PENDING', N'PAID', N'SHIPPED', N'DELIVERED', N'CANCELLED'))
);
GO

-- =============================================
-- 8. OrderItems
-- =============================================
CREATE TABLE OrderItems (
    Id        BIGINT IDENTITY(1,1) NOT NULL,
    OrderId   BIGINT               NOT NULL,
    ProductId BIGINT               NOT NULL,
    Quantity  INT                  NOT NULL,
    UnitPrice DECIMAL(12,2)        NOT NULL,
    Subtotal  DECIMAL(12,2)        NOT NULL,

    CONSTRAINT PK_OrderItems                PRIMARY KEY (Id),
    CONSTRAINT UQ_OrderItems_Order_Product  UNIQUE (OrderId, ProductId),
    CONSTRAINT FK_OrderItems_Orders         FOREIGN KEY (OrderId) REFERENCES Orders(Id),
    CONSTRAINT FK_OrderItems_Products       FOREIGN KEY (ProductId) REFERENCES Products(Id),
    CONSTRAINT CK_OrderItems_Quantity       CHECK (Quantity > 0),
    CONSTRAINT CK_OrderItems_UnitPrice      CHECK (UnitPrice > 0),
    CONSTRAINT CK_OrderItems_Subtotal       CHECK (Subtotal > 0)
);
GO

-- =============================================
-- 9. Invoices (1:1 with Orders)
-- =============================================
CREATE TABLE Invoices (
    Id            BIGINT IDENTITY(1,1) NOT NULL,
    OrderId       BIGINT               NOT NULL,
    InvoiceNumber NVARCHAR(50)         NOT NULL,
    IssuedDate    DATETIME2            NOT NULL CONSTRAINT DF_Invoices_IssuedDate DEFAULT (SYSUTCDATETIME()),
    TotalAmount   DECIMAL(12,2)        NOT NULL,
    Status        NVARCHAR(20)         NOT NULL CONSTRAINT DF_Invoices_Status DEFAULT (N'ISSUED'),

    CONSTRAINT PK_Invoices               PRIMARY KEY (Id),
    CONSTRAINT UQ_Invoices_OrderId       UNIQUE (OrderId),
    CONSTRAINT UQ_Invoices_InvoiceNumber UNIQUE (InvoiceNumber),
    CONSTRAINT FK_Invoices_Orders        FOREIGN KEY (OrderId) REFERENCES Orders(Id),
    CONSTRAINT CK_Invoices_TotalAmount   CHECK (TotalAmount >= 0),
    CONSTRAINT CK_Invoices_Status        CHECK (Status IN (N'ISSUED', N'PAID', N'VOID'))
);
GO

-- =============================================
-- 10. Payments (1:N with Orders)
-- =============================================
CREATE TABLE Payments (
    Id                   BIGINT IDENTITY(1,1) NOT NULL,
    OrderId              BIGINT               NOT NULL,
    PaymentMethod        NVARCHAR(30)         NOT NULL,
    Amount               DECIMAL(12,2)        NOT NULL,
    PaymentDate          DATETIME2            NOT NULL CONSTRAINT DF_Payments_PaymentDate DEFAULT (SYSUTCDATETIME()),
    Status               NVARCHAR(20)         NOT NULL CONSTRAINT DF_Payments_Status DEFAULT (N'PENDING'),
    TransactionReference NVARCHAR(100)        NOT NULL,

    CONSTRAINT PK_Payments                      PRIMARY KEY (Id),
    CONSTRAINT UQ_Payments_TransactionReference UNIQUE (TransactionReference),
    CONSTRAINT FK_Payments_Orders               FOREIGN KEY (OrderId) REFERENCES Orders(Id),
    CONSTRAINT CK_Payments_PaymentMethod        CHECK (PaymentMethod IN (N'CREDIT_CARD', N'BANK_TRANSFER')),
    CONSTRAINT CK_Payments_Amount               CHECK (Amount > 0),
    CONSTRAINT CK_Payments_Status               CHECK (Status IN (N'PENDING', N'COMPLETED', N'FAILED', N'REFUNDED'))
);
GO

-- =============================================
-- Performance Indexes on Foreign Keys
-- =============================================
CREATE INDEX IX_Users_RoleId          ON Users(RoleId);
CREATE INDEX IX_Products_VendorId     ON Products(VendorId);
CREATE INDEX IX_Products_CategoryId   ON Products(CategoryId);
CREATE INDEX IX_Products_Status       ON Products(Status);
CREATE INDEX IX_Orders_CustomerId     ON Orders(CustomerId);
CREATE INDEX IX_OrderItems_OrderId    ON OrderItems(OrderId);
CREATE INDEX IX_OrderItems_ProductId  ON OrderItems(ProductId);
CREATE INDEX IX_Payments_OrderId      ON Payments(OrderId);
GO