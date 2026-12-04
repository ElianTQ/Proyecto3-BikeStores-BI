USE BikeStoresDW;
GO

DROP TABLE IF EXISTS dbo.FactInventory;
DROP TABLE IF EXISTS dbo.FactSales;
DROP TABLE IF EXISTS dbo.DimOrder;
DROP TABLE IF EXISTS dbo.DimStaff;
DROP TABLE IF EXISTS dbo.DimCustomer;
DROP TABLE IF EXISTS dbo.DimStore;
DROP TABLE IF EXISTS dbo.DimProduct;
DROP TABLE IF EXISTS dbo.DimDate;
GO

CREATE TABLE dbo.DimDate (
    DateKey      INT          NOT NULL PRIMARY KEY,
    FullDate     DATE         NOT NULL,
    [Year]       INT          NOT NULL,
    [Quarter]    TINYINT      NOT NULL,
    [Month]      TINYINT      NOT NULL,
    MonthName     VARCHAR(20) NOT NULL,
    [Day]        TINYINT      NOT NULL,
    DayOfWeekNum TINYINT      NOT NULL,
    DayName       VARCHAR(20) NOT NULL
);
GO

CREATE TABLE dbo.DimProduct (
    ProductKey   INT IDENTITY(1,1) PRIMARY KEY,
    ProductID    INT           NOT NULL,
    ProductName   VARCHAR(255) NOT NULL,
    BrandName     VARCHAR(255) NOT NULL,
    CategoryName  VARCHAR(255) NOT NULL,
    ModelYear    SMALLINT      NOT NULL,
    ListPrice    DECIMAL(10,2) NOT NULL
);
CREATE UNIQUE INDEX UX_DimProduct_ProductID ON dbo.DimProduct (ProductID);
GO

CREATE TABLE dbo.DimStore (
    StoreKey  INT IDENTITY(1,1) PRIMARY KEY,
    StoreID   INT           NOT NULL,
    StoreName  VARCHAR(255) NOT NULL,
    Phone      VARCHAR(25)  NULL,
    Email      VARCHAR(255) NULL,
    Street     VARCHAR(255) NULL,
    City       VARCHAR(255) NULL,
    [State]    VARCHAR(10)  NULL,
    ZipCode    VARCHAR(10)  NULL
);
CREATE UNIQUE INDEX UX_DimStore_StoreID ON dbo.DimStore (StoreID);
GO

CREATE TABLE dbo.DimOrder (
    OrderKey        INT IDENTITY(1,1) PRIMARY KEY,
    OrderID         INT          NOT NULL,
    OrderStatus     TINYINT      NOT NULL,
    OrderStatusDesc  VARCHAR(20) NOT NULL
);
CREATE UNIQUE INDEX UX_DimOrder_OrderID ON dbo.DimOrder (OrderID);
GO

CREATE TABLE dbo.DimCustomer (
    CustomerKey INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID  INT           NOT NULL,
    FullName     VARCHAR(512) NOT NULL,
    Phone        VARCHAR(25)  NULL,
    Email        VARCHAR(255) NULL,
    Street       VARCHAR(255) NULL,
    City         VARCHAR(255) NULL,
    [State]      VARCHAR(25)  NULL,
    ZipCode      VARCHAR(10)  NULL,
    StartDate   DATE          NOT NULL,
    EndDate     DATE          NULL
);
CREATE INDEX IX_DimCustomer_CustomerID ON dbo.DimCustomer (CustomerID, EndDate);
GO

CREATE TABLE dbo.DimStaff (
    StaffKey    INT IDENTITY(1,1) PRIMARY KEY,
    StaffID     INT           NOT NULL,
    FullName     VARCHAR(512) NOT NULL,
    Email        VARCHAR(255) NULL,
    Phone        VARCHAR(25)  NULL,
    StoreName    VARCHAR(255) NULL,
    Active      TINYINT       NOT NULL,
    ManagerName  VARCHAR(512) NULL,
    StartDate   DATE          NOT NULL,
    EndDate     DATE          NULL
);
CREATE INDEX IX_DimStaff_StaffID ON dbo.DimStaff (StaffID, EndDate);
GO

CREATE TABLE dbo.FactSales (
    SalesKey         INT IDENTITY(1,1) PRIMARY KEY,
    OrderID          INT           NOT NULL,
    ItemID           INT           NOT NULL,
    OrderDateKey     INT           NOT NULL REFERENCES dbo.DimDate (DateKey),
    RequiredDateKey  INT           NOT NULL REFERENCES dbo.DimDate (DateKey),
    ShippedDateKey   INT           NOT NULL REFERENCES dbo.DimDate (DateKey),
    ProductKey       INT           NOT NULL REFERENCES dbo.DimProduct (ProductKey),
    CustomerKey      INT           NOT NULL REFERENCES dbo.DimCustomer (CustomerKey),
    StaffKey         INT           NOT NULL REFERENCES dbo.DimStaff (StaffKey),
    StoreKey         INT           NOT NULL REFERENCES dbo.DimStore (StoreKey),
    OrderKey         INT           NOT NULL REFERENCES dbo.DimOrder (OrderKey),
    Quantity         INT           NOT NULL,
    UnitPrice        DECIMAL(10,2) NOT NULL,
    DiscountPct      DECIMAL(4,2)  NOT NULL,
    GrossAmount      DECIMAL(12,2) NOT NULL,
    DiscountAmount   DECIMAL(12,2) NOT NULL,
    NetAmount        DECIMAL(12,2) NOT NULL
);
CREATE UNIQUE INDEX UX_FactSales_Order_Item ON dbo.FactSales (OrderID, ItemID);
GO

CREATE TABLE dbo.FactInventory (
    InventoryKey INT IDENTITY(1,1) PRIMARY KEY,
    ProductKey   INT NOT NULL REFERENCES dbo.DimProduct (ProductKey),
    StoreKey     INT NOT NULL REFERENCES dbo.DimStore (StoreKey),
    Quantity     INT NOT NULL,
    LoadDateKey  INT NOT NULL REFERENCES dbo.DimDate (DateKey)
);
GO

;WITH Fechas AS (
    SELECT CAST('2016-01-01' AS DATE) AS d
    UNION ALL
    SELECT DATEADD(DAY, 1, d) FROM Fechas WHERE d < '2030-12-31'
)
INSERT INTO dbo.DimDate (DateKey, FullDate, [Year], [Quarter], [Month], MonthName, [Day], DayOfWeekNum, DayName)
SELECT YEAR(d) * 10000 + MONTH(d) * 100 + DAY(d),
       d,
       YEAR(d),
       DATEPART(QUARTER, d),
       MONTH(d),
       DATENAME(MONTH, d),
       DAY(d),
       DATEPART(WEEKDAY, d),
       DATENAME(WEEKDAY, d)
FROM (
    SELECT d FROM Fechas
    UNION ALL
    SELECT CAST('1900-01-01' AS DATE)
) x
OPTION (MAXRECURSION 0);
GO

SELECT COUNT(*) AS FilasDimDate FROM dbo.DimDate;
GO