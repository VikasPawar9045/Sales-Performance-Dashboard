-- Sales Performance Dashboard | Vikas Pawar
-- Run after Data_Cleaning.sql. Money is INR. Percent columns are on a 0-100 scale.
USE VikasRetailPortfolio;
GO

-- 01. Net revenue after line discounts.
SELECT SUM(SalesAmount) AS TotalRevenue FROM dbo.Fact_Sales;

-- 02. An order can contain more than one product.
SELECT COUNT(DISTINCT OrderID) AS TotalOrders FROM dbo.Fact_Sales;

-- 03. Gross profit and sales-weighted margin.
SELECT SUM(Profit) AS TotalProfit,
       ROUND(100.0 * SUM(Profit) / NULLIF(SUM(SalesAmount), 0), 2) AS MarginPct
FROM dbo.Fact_Sales;

-- 04. Average order value.
SELECT ROUND(SUM(SalesAmount) / NULLIF(COUNT(DISTINCT OrderID), 0), 2) AS AverageOrderValue
FROM dbo.Fact_Sales;

-- 05. Sort actual month dates so January 2024 and January 2025 stay separate.
SELECT d.MonthStart, SUM(f.SalesAmount) AS Sales, SUM(f.Profit) AS Profit
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Date AS d ON f.OrderDate = d.[Date]
GROUP BY d.MonthStart
ORDER BY d.MonthStart;

-- 06. Leave growth blank if the prior calendar year is absent.
WITH Annual AS (
    SELECT YEAR(OrderDate) AS SalesYear, SUM(SalesAmount) AS Sales,
           COUNT(DISTINCT OrderID) AS Orders
    FROM dbo.Fact_Sales
    GROUP BY YEAR(OrderDate)
),
Comparison AS (
    SELECT SalesYear, Orders, Sales,
           CASE WHEN LAG(SalesYear) OVER (ORDER BY SalesYear) = SalesYear - 1
                THEN LAG(Sales) OVER (ORDER BY SalesYear) END AS PriorSales
    FROM Annual
)
SELECT SalesYear, Orders, Sales, PriorSales,
       ROUND(100.0 * (Sales - PriorSales) / NULLIF(PriorSales, 0), 2) AS YoYGrowthPct
FROM Comparison ORDER BY SalesYear;

-- 07. Category sales, profit and margin.
SELECT p.Category, SUM(f.SalesAmount) AS Sales, SUM(f.Profit) AS Profit,
       ROUND(100.0 * SUM(f.Profit) / NULLIF(SUM(f.SalesAmount), 0), 2) AS MarginPct
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Product AS p ON f.ProductID = p.ProductID
GROUP BY p.Category ORDER BY Sales DESC;

-- 08. Compare order volume with basket size by region.
SELECT r.Region, SUM(f.SalesAmount) AS Sales, COUNT(DISTINCT f.OrderID) AS Orders,
       ROUND(SUM(f.SalesAmount) / NULLIF(COUNT(DISTINCT f.OrderID), 0), 2) AS AOV
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Region AS r ON f.State = r.State
GROUP BY r.Region ORDER BY Sales DESC;

-- 09. Ten highest-revenue products.
SELECT TOP (10) p.ProductID, p.ProductName, SUM(f.SalesAmount) AS Sales,
       SUM(f.Quantity) AS Units, SUM(f.Profit) AS Profit
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Product AS p ON f.ProductID = p.ProductID
GROUP BY p.ProductID, p.ProductName ORDER BY Sales DESC, p.ProductID;

-- 10. Ten lowest-revenue products among those sold.
SELECT TOP (10) p.ProductID, p.ProductName, SUM(f.SalesAmount) AS Sales
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Product AS p ON f.ProductID = p.ProductID
GROUP BY p.ProductID, p.ProductName ORDER BY Sales ASC, p.ProductID;

-- 11. Top customers by spend.
SELECT TOP (10) c.CustomerID, c.Segment, COUNT(DISTINCT f.OrderID) AS Orders,
       SUM(f.SalesAmount) AS Spend
FROM dbo.Fact_Sales AS f
JOIN dbo.Dim_Customer AS c ON f.CustomerID = c.CustomerID
GROUP BY c.CustomerID, c.Segment ORDER BY Spend DESC, c.CustomerID;

-- 12. Skip comparisons across a gap. December to January is consecutive.
WITH Monthly AS (
    SELECT DATEFROMPARTS(YEAR(OrderDate), MONTH(OrderDate), 1) AS MonthStart,
           SUM(SalesAmount) AS Sales
    FROM dbo.Fact_Sales
    GROUP BY DATEFROMPARTS(YEAR(OrderDate), MONTH(OrderDate), 1)
),
Comparison AS (
    SELECT MonthStart, Sales,
           CASE WHEN LAG(MonthStart) OVER (ORDER BY MonthStart) = DATEADD(month, -1, MonthStart)
                THEN LAG(Sales) OVER (ORDER BY MonthStart) END AS PreviousSales
    FROM Monthly
)
SELECT MonthStart, Sales, PreviousSales,
       ROUND(100.0 * (Sales - PreviousSales) / NULLIF(PreviousSales, 0), 2) AS MoMGrowthPct
FROM Comparison ORDER BY MonthStart;

-- 13. Product shares and the combined share of the highest-selling 10% of products.
-- RANK shows ties. ROW_NUMBER breaks ties by ID to keep the group size exact.
WITH Products AS (
    SELECT p.ProductID, p.ProductName, SUM(f.SalesAmount) AS Sales
    FROM dbo.Fact_Sales AS f
    JOIN dbo.Dim_Product AS p ON f.ProductID = p.ProductID
    GROUP BY p.ProductID, p.ProductName
),
Ranked AS (
    SELECT *, RANK() OVER (ORDER BY Sales DESC) AS SalesRank,
           ROW_NUMBER() OVER (ORDER BY Sales DESC, ProductID) AS PositionNo,
           CEILING(COUNT(*) OVER () * 0.10) AS TopCount,
           SUM(Sales) OVER () AS AllSales
    FROM Products
),
Shares AS (
    SELECT *, SUM(CASE WHEN PositionNo <= TopCount THEN Sales ELSE 0 END)
              OVER () AS TopGroupSales
    FROM Ranked
)
SELECT SalesRank, ProductID, ProductName, Sales,
       ROUND(100.0 * Sales / NULLIF(AllSales, 0), 2) AS ProductSharePct,
       TopCount, TopGroupSales,
       ROUND(100.0 * TopGroupSales / NULLIF(AllSales, 0), 2) AS TopGroupSharePct
FROM Shares ORDER BY PositionNo;

-- 14. Find repeated line IDs in the source before cleaning.
SELECT SalesLineID, COUNT(*) AS Copies, COUNT(*) - 1 AS ExtraRows
FROM dbo.Sales_Raw GROUP BY SalesLineID HAVING COUNT(*) > 1
ORDER BY SalesLineID;

-- 15. Inspect missing source values, including empty text fields.
SELECT SalesLineID, OrderID, OrderDate, CustomerID, ProductID, Quantity, UnitPrice,
       Discount, SalesAmount, Cost, Profit
FROM dbo.Sales_Raw
WHERE NULLIF(TRIM(SalesLineID), '') IS NULL OR NULLIF(TRIM(OrderID), '') IS NULL
   OR OrderDate IS NULL OR NULLIF(TRIM(CustomerID), '') IS NULL
   OR NULLIF(TRIM(Segment), '') IS NULL OR NULLIF(TRIM(ProductID), '') IS NULL
   OR NULLIF(TRIM(ProductName), '') IS NULL OR NULLIF(TRIM(Category), '') IS NULL
   OR NULLIF(TRIM(SubCategory), '') IS NULL OR NULLIF(TRIM(Region), '') IS NULL
   OR NULLIF(TRIM(State), '') IS NULL OR Quantity IS NULL OR UnitPrice IS NULL
   OR Discount IS NULL OR SalesAmount IS NULL OR Cost IS NULL OR Profit IS NULL
ORDER BY SalesLineID;
