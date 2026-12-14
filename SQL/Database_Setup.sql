-- Sales Performance Dashboard | Vikas Pawar
-- SQL Server 2017+ | Run in SSMS on a local instance with database/bulk permissions.
-- Put the project under C:\ or edit the single file path below.
USE master;
GO
IF DB_ID(N'VikasRetailPortfolio') IS NULL
    CREATE DATABASE VikasRetailPortfolio;
GO
USE VikasRetailPortfolio;
GO

-- Keep the original values so the quality checks can be repeated.
IF OBJECT_ID('dbo.Sales_Raw', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Sales_Raw (
        SalesLineID varchar(12), OrderID varchar(12), OrderDate date,
        CustomerID varchar(12), Segment varchar(30), ProductID varchar(12),
        ProductName varchar(80), Category varchar(40), SubCategory varchar(40),
        Region varchar(20), State varchar(40), Quantity int,
        UnitPrice decimal(14,2), Discount decimal(5,4),
        SalesAmount decimal(14,2), Cost decimal(14,2), Profit decimal(14,2)
    );
END;
GO

-- Do not append the same file on a second run. The supplied CSV uses UTF-8 and LF.
IF NOT EXISTS (SELECT 1 FROM dbo.Sales_Raw)
BEGIN
    BULK INSERT dbo.Sales_Raw
    FROM 'C:\Sales-Performance-Dashboard\Data\Retail_Sales.csv'
    WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a',
          CODEPAGE = '65001', KEEPNULLS, MAXERRORS = 0);
END;
GO
SELECT COUNT(*) AS RawRows, COUNT(DISTINCT SalesLineID) AS UniqueLines,
       MIN(OrderDate) AS StartDate, MAX(OrderDate) AS EndDate
FROM dbo.Sales_Raw;

