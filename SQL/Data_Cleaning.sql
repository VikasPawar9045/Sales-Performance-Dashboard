-- Sales Performance Dashboard | Vikas Pawar
-- Run after Database_Setup.sql. Views keep the original file and staging table intact.
USE VikasRetailPortfolio;
GO

-- Remove identical copies. A repeat order number alone is not a duplicate.
CREATE OR ALTER VIEW dbo.Sales_Checked AS
WITH UniqueRows AS (
    SELECT DISTINCT * FROM dbo.Sales_Raw
),
Standardised AS (
    SELECT TRIM(SalesLineID) AS SalesLineID, TRIM(OrderID) AS OrderID, OrderDate,
           TRIM(CustomerID) AS CustomerID, TRIM(Segment) AS Segment,
           TRIM(ProductID) AS ProductID, TRIM(ProductName) AS ProductName,
           CASE UPPER(TRIM(Category))
               WHEN 'HOME & KITCHEN' THEN 'Home & Kitchen'
               WHEN 'ELECTRONICS' THEN 'Electronics'
               WHEN 'FURNITURE' THEN 'Furniture'
               WHEN 'APPAREL' THEN 'Apparel'
               WHEN 'SPORTS' THEN 'Sports'
               ELSE TRIM(Category)
           END AS Category,
           TRIM(SubCategory) AS SubCategory, TRIM(Region) AS Region, TRIM(State) AS State,
           Quantity, UnitPrice, COALESCE(Discount, 0) AS Discount,
           SalesAmount AS SourceSales, Cost, Profit AS SourceProfit
    FROM UniqueRows
    WHERE NULLIF(TRIM(SalesLineID), '') IS NOT NULL
      AND NULLIF(TRIM(OrderID), '') IS NOT NULL AND OrderDate IS NOT NULL
      AND NULLIF(TRIM(CustomerID), '') IS NOT NULL AND NULLIF(TRIM(ProductID), '') IS NOT NULL
      AND NULLIF(TRIM(State), '') IS NOT NULL AND Quantity > 0
      AND UnitPrice >= 0 AND Cost >= 0 AND COALESCE(Discount, 0) BETWEEN 0 AND 1
),
Priced AS (
    SELECT *, CAST(ROUND(Quantity * UnitPrice * (1 - Discount), 2) AS decimal(14,2)) AS SalesAmount
    FROM Standardised
)
SELECT *, CAST(SalesAmount - Cost AS decimal(14,2)) AS Profit
FROM Priced;
GO

-- Stop and investigate if one ID describes different lines. The sample has no conflicts.
IF EXISTS (SELECT SalesLineID FROM dbo.Sales_Checked GROUP BY SalesLineID HAVING COUNT(*) > 1)
    THROW 50001, 'Conflicting sales line IDs. Review the source before analysis.', 1;

SELECT COUNT(*) AS CleanRows,
       SUM(CASE WHEN SourceSales IS NULL OR SourceSales <> SalesAmount THEN 1 ELSE 0 END) AS RebuiltSales,
       SUM(CASE WHEN SourceProfit IS NULL THEN 1 ELSE 0 END) AS MissingProfit,
       SUM(CASE WHEN SourceProfit <> Profit THEN 1 ELSE 0 END) AS IncorrectProfit
FROM dbo.Sales_Checked;
GO

CREATE OR ALTER VIEW dbo.Dim_Product AS
SELECT DISTINCT ProductID, ProductName, Category, SubCategory FROM dbo.Sales_Checked;
GO
CREATE OR ALTER VIEW dbo.Dim_Customer AS
SELECT DISTINCT CustomerID, Segment FROM dbo.Sales_Checked;
GO
-- Each state belongs to one region.
CREATE OR ALTER VIEW dbo.Dim_Region AS
SELECT DISTINCT State, Region FROM dbo.Sales_Checked;
GO
-- The supplied file has transactions on all 731 dates. Power Query builds a full calendar.
CREATE OR ALTER VIEW dbo.Dim_Date AS
SELECT DISTINCT OrderDate AS [Date], YEAR(OrderDate) AS [Year],
       MONTH(OrderDate) AS MonthNo, LEFT(DATENAME(month, OrderDate), 3) AS [Month],
       DATEFROMPARTS(YEAR(OrderDate), MONTH(OrderDate), 1) AS MonthStart
FROM dbo.Sales_Checked;
GO
CREATE OR ALTER VIEW dbo.Fact_Sales AS
SELECT SalesLineID, OrderID, OrderDate, CustomerID, ProductID, State,
       Quantity, UnitPrice, Discount, SalesAmount, Cost, Profit
FROM dbo.Sales_Checked;
GO

-- Both totals should match the corresponding Power BI cards.
SELECT COUNT(*) AS SalesLines, COUNT(DISTINCT OrderID) AS Orders,
       SUM(SalesAmount) AS Sales, SUM(Profit) AS Profit
FROM dbo.Fact_Sales;

