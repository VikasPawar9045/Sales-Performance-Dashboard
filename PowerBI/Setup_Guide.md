# Sales Performance Dashboard

**Vikas Pawar** · Power BI Desktop guide

## 1. Open the dashboard

1. Extract the ZIP. Open [Sales_Performance_Dashboard.pbix](../Sales_Performance_Dashboard.pbix) in a recent Windows version of Power BI Desktop. The PBIX contains the five imported tables, 12 measures and one report page.
2. Start with all four slicers cleared. Select a year, month, region or category to filter the report. Hover over the trend for growth rates. Scroll through the product matrix to compare all 100 products.
3. Use the two test selections in section 5 to check the results. The first two cards show millions, so compare unrounded totals in DAX query view.

### Optional refresh from a file

The report contains a compressed copy of [Retail_Sales.csv](../Data/Retail_Sales.csv). Changes to a separate CSV on your computer do not update the embedded snapshot.

To use your own copy, save a separate PBIX first. Select **Home > Transform data > Sales_Staging > Advanced Editor**. Replace the entire expression with the first query in [Power_Query_M_Code.txt](../Power_Query/Power_Query_M_Code.txt), from `let` through the final `CheckProfit`. Set the path in `File.Contents`, choose **Done > Close & Apply**, then select **Refresh**. Leave the five loaded queries and all measures in place. Use the same 17-column CSV structure.

## 2. Rebuild from a blank report for practice

The following steps are optional. The supplied PBIX already includes this model and page.

1. In Desktop, start a blank report. In **Options > Current File > Data Load**, turn off Auto date/time for this file. Open **Transform data**.
2. Choose **New Source > Blank Query**. Rename it `Sales_Staging`. Open **Advanced Editor** and replace its contents with the first expression from [Power_Query_M_Code.txt](../Power_Query/Power_Query_M_Code.txt), starting at `let` and ending with `CheckProfit`. Change the file path. Right-click the query and clear **Enable load**.
3. Repeat for `Fact_Sales`, `Dim_Product`, `Dim_Customer`, `Dim_Region` and `Dim_Date`. Use each corresponding code block, including the final step name after `in`. Keep these five queries loaded. Select **Close & Apply**.
4. In Model view, use **Manage relationships** to confirm or add the following active relationships. Remove any automatically detected extra links in this new model. Select **Single** cross-filter direction from the one side to the many side.

| One side | Many side | Unique rows on one side |
| --- | --- | ---: |
| Dim_Product[ProductID] | Fact_Sales[ProductID] | 100 |
| Dim_Customer[CustomerID] | Fact_Sales[CustomerID] | 6,113 |
| Dim_Date[Date] | Fact_Sales[OrderDate] | 731 |
| Dim_Region[State] | Fact_Sales[State] | 16 |

5. Select **Dim_Date > Table tools > Mark as date table** and choose **Date**. Select **Month > Column tools > Sort by column > MonthNo**. Format `MonthStart` as `MMM yyyy`. Use the plain columns in the visuals instead of an automatic date hierarchy.
6. Select **Fact_Sales > New measure**. Create the [12 DAX measures](../DAX/DAX_Measures.txt) individually in file order. Format money as INR currency with two decimals, counts as whole numbers and rates as percentages with two decimals. Leave each percentage formula as a ratio.
7. Select **View > Themes > Browse for themes** and load [Dashboard_Theme.json](Dashboard_Theme.json). Set canvas type to **Custom**, width 1,600 and height 1,000 under **Format page > Canvas settings**. Use a canvas background of `#EDF3F7` at 0% transparency.

[Open the relationship diagram](../Screenshots/Data_Model.png) · [Open the dashboard design](../Screenshots/Dashboard_Preview.png)

## 3. Recreate the single report page

Set the page name to **Sales Performance Dashboard**. Enter positions under **Format visual > General > Properties**. Each row below uses X, Y, width and height in pixels.

| Item | X | Y | W | H | Fields and formatting |
| --- | ---: | ---: | ---: | ---: | --- |
| Title text box | 0 | 0 | 1600 | 108 | Navy background, white 26 pt title and a small line reading RETAIL ANALYTICS / INDIA / 2024–2025. Send to back. |
| Year slicer | 796 | 18 | 140 | 72 | Dim_Date[Year] |
| Month slicer | 952 | 18 | 150 | 72 | Dim_Date[Month] sorted by MonthNo |
| Region slicer | 1118 | 18 | 176 | 72 | Dim_Region[Region] |
| Category slicer | 1310 | 18 | 262 | 72 | Dim_Product[Category] |
| Total Sales card | 28 | 128 | 296 | 110 | [Total Sales], millions, two decimals, navy fill and white number |
| Total Profit card | 340 | 128 | 296 | 110 | [Total Profit], millions, two decimals |
| Total Orders card | 652 | 128 | 296 | 110 | [Total Orders], no scaling, zero decimals |
| Profit Margin % card | 964 | 128 | 296 | 110 | [Profit Margin %], two decimals |
| Average Order Value card | 1276 | 128 | 296 | 110 | [Average Order Value], no scaling, two decimals |
| Monthly Sales Trend | 28 | 254 | 635 | 302 | Line chart. X = Month, Y = [Total Sales], legend = Year. Add [MoM Growth %] and [YoY Growth %] to tooltips. |
| Sales by Category | 679 | 254 | 491 | 302 | Clustered bar. Y = Category, X = [Total Sales]. Show [Total Profit] and [Profit Margin %] in tooltips. |
| Regional Sales | 1186 | 254 | 386 | 302 | Clustered column. X = Region, Y = [Total Sales]. Add [Total Orders] and [Average Order Value] to tooltips. |
| Top 10 Products | 28 | 572 | 536 | 374 | Clustered bar. Y = ProductName, X = [Total Sales]. Add [Total Profit] and [Total Quantity] to tooltips. |
| Sales by Year | 580 | 572 | 388 | 374 | Donut. Legend = Year, values = [Total Sales], labels = percent of total with two decimals. Add [YoY Growth %] to tooltips. |
| Product Performance | 984 | 572 | 588 | 374 | Matrix. Rows = ProductName. Values = [Total Sales], [Total Profit], [Profit Margin %], [Sales Contribution %]. Use 9 pt text and keep the grand total. |
| Footer | 0 | 954 | 1600 | 46 | Developed by Vikas Pawar. Mention simulated retail data, dates and INR. |

- Use **Dropdown** slicers with all values initially selected. Use **Format > Edit interactions** to check that each slicer filters all eleven data visuals.
- Use Segoe UI, 14 pt semibold titles, 10–11 pt labels and 25 pt card numbers. Use white panels, light borders, 10 px corners and 16 px gaps. Use `#102A46` for navy, `#008D86` for teal and `#254869` for the second series. In the line and donut charts, use navy for 2024 and teal for 2025.
- Sort both bar charts, the column chart and the matrix by **Total Sales descending**. For the product bar only, select **Filters on this visual > ProductName > Top N > Top 10**. Drag **Total Sales** to **By value**, then choose **Apply filter**. Leave all products in the matrix.
- Use display names Product, Sales, Profit, Margin and Share in the matrix. The contribution denominator keeps the slicer selections and removes the individual product row. Do not sum the displayed rounded percentages to compute a group share.
- The [HTML preview](../Screenshots/Interactive_Preview.html) uses the supplied data snapshot. Its reset button, hover details, exact card captions and spacing are preview features. Native Power BI styling may differ. Clear the four slicers to reset Desktop.

## 4. Cleaning rules

| Check | Expected outcome |
| --- | --- |
| Grain | 50,025 raw records. Remove 25 identical copies. Keep 50,000 distinct SalesLineID values. |
| Keys | Reject missing line, order, date, product, customer or state keys. Stop on conflicting line IDs. No such conflicts occur in this file. |
| Names | Trim 120 product names. Correct 80 padded or upper-case category labels. |
| Types | ISO order date, whole-number quantity, decimal discount rate, fixed-decimal INR values. |
| Discounts | All 40 blanks are full-price lines. The M check requires the original sale to match quantity times price before filling zero. |
| Sales | Round quantity × unit price × (1 − discount) to two decimals. Eight supplied amounts differ. |
| Profit | Subtract the entire line cost once. Fill 16 blanks and correct 8 other values. Keep 605 genuinely loss-making lines. |
| Calendar | Generate every date from 1 January 2024 through 31 December 2025. Add Year, Month, MonthNo and MonthStart. |

In Power Query, use column profiling on the **entire dataset** in Sales_Staging to review SalesCorrected and ProfitCorrected. They flag 8 and 24 rows respectively. Only the rebuilt amounts flow into Fact_Sales.

## 5. Verify the refresh

| Filter state | Sales | Gross profit | Orders | Margin | Average order |
| --- | ---: | ---: | ---: | ---: | ---: |
| All filters cleared | ₹110,576,310.60 | ₹27,766,330.92 | 27,934 | 25.11% | ₹3,958.48 |
| 2025, Oct, West, Electronics | ₹816,096.50 | ₹119,215.44 | 251 | 14.61% | ₹3,251.38 |

In **DAX query view**, run these checks separately. The query editor expects `EVALUATE`, while the New measure formula bar expects a measure definition.

```dax
EVALUATE
ROW (
    "Lines", COUNTROWS ( Fact_Sales ),
    "Sales", [Total Sales], "Profit", [Total Profit],
    "Orders", [Total Orders], "Units", [Total Quantity],
    "Customers", [Total Customers], "AOV", [Average Order Value],
    "Margin", [Profit Margin %]
)
```

Expect 75,907 units, 6,113 customers and the unfiltered totals above.

```dax
EVALUATE
SUMMARIZECOLUMNS (
    Dim_Date[MonthStart],
    "Sales", [Total Sales], "Prior month", [Previous Month Sales],
    "MoM", [MoM Growth %], "Prior year", [Previous Year Sales],
    "YoY", [YoY Growth %]
)
ORDER BY Dim_Date[MonthStart]
```

The first month has no earlier comparison. October 2025 should show ₹6,727,854.20, up 43.92% from September 2025 and 18.06% from October 2024. A percentage may be displayed as a decimal in query view. On the unfiltered matrix, Smart Watch should contribute 5.19% and the total should be 100%.

## 6. Run the SQL analysis independently

1. Use SQL Server 2017 or newer with SSMS. The setup creates a dedicated `VikasRetailPortfolio` database if absent. Use an instance where you have database creation and bulk import permissions.
2. Edit the path in [Database_Setup.sql](../SQL/Database_Setup.sql). The SQL Server service must be able to read it on the server machine. Keep the CSV as UTF-8 with LF line endings. The script skips loading a non-empty staging table.
3. Run the setup, then [Data_Cleaning.sql](../SQL/Data_Cleaning.sql) to create views and inspect the audit. Run [Sales_Analysis.sql](../SQL/Sales_Analysis.sql). Query 13 repeats the top-group amount and percentage on every product row. Read those values once.
4. Cross-check queries 1–4 against the cards and queries 5, 6 and 12 against monthly and annual comparisons. The SQL date view uses observed dates because every day is present. For data with missing days, use a continuous calendar.

## Verification scope

I used BIcraft to load all six Power Query expressions, export the PBIX, read its embedded model and render the page. The five table counts, four active relationships and twelve measures matched the project definitions. I checked all 24 months, 100 product shares, five categories, four regions, both years and the combined filter example against an independent calculation. The PBIX contains a byte-for-byte copy of the supplied CSV.

The page preview is a render of the PBIX. Fonts and spacing can vary in Power BI Desktop. I have not opened or refreshed this file in the Windows application. I tested equivalent SQL calculations in SQLite. The T-SQL scripts still need a native SQL Server check.
