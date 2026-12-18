# Sales Performance Dashboard

**Vikas Pawar** · Data Analyst · [GitHub](https://github.com/VikasPawar9045)

I wanted to know how much revenue a retailer would cover by prioritising its ten biggest sellers. Would those ten products be enough to guide stock planning?

I wrote **SQL Server** queries, prepared the data in **Power Query** and built a **Power BI** project with **DAX** measures to compare two years of simulated Indian retail sales. The ten leading products generated **34.81%** of sales. The other 90 accounted for almost two-thirds.

[**Open the Power BI file**](Sales_Performance_Dashboard.pbix) · [Business insights](Documentation/Business_Insights.pdf) · [Data model](Screenshots/Data_Model.png)

![Sales Performance Dashboard with five KPI cards, four slicers, monthly sales, category and region comparisons, a product ranking, annual shares and a matrix](Screenshots/Dashboard_Preview.png)

*Preview rendered from the included PBIX. For an interactive browser preview, download [Interactive_Preview.html](Screenshots/Interactive_Preview.html) and open it locally.*

## What I measured

| Net sales | Gross profit | Orders | Gross margin | Average order value |
| ---: | ---: | ---: | ---: | ---: |
| ₹110,576,310.60 | ₹27,766,330.92 | 27,934 | 25.11% | ₹3,958.48 |

I compared monthly and annual growth, ranked products and customers, and checked whether the largest categories and regions also had better margins or larger baskets.

## Data and cleaning

I used a [simulated CSV](Data/Retail_Sales.csv) created for this project. It covers 1 January 2024 through 31 December 2025, with 100 products, 6,113 purchasing customers and 16 states. It contains no real customer details. I used INR throughout and treated profit as sales after discount less product cost.

I kept the original 50,025 rows for audit. I removed 25 exact copies, trimmed product names and standardised category labels. I checked the 40 missing discounts against full-price sales before treating them as zero. I recalculated eight incorrect sales amounts and repaired 24 profit values, including 16 blanks.

For example, order `SO000002` contains a Fruit Bowl and a Classic Tee. I kept both lines and counted the order once.

## Model and analysis

- **Power Query** · I used [six queries](Power_Query/Power_Query_M_Code.txt) to clean the CSV, build a calendar and load five tables. The PBIX embeds the source CSV. The text file shows how to load it from disk instead.
- **Data model** · Each row of `Fact_Sales` represents one order line. Date, product, customer and state each filter the fact table through a one-to-many relationship. [View the star schema](Screenshots/Data_Model.png).
- **SQL Server** · My [15 queries](SQL/Sales_Analysis.sql) cover KPIs, trends, rankings and data checks. I used `LAG` for growth and ranked products by revenue to test the 60% assumption. Queries 6 and 12 leave growth blank if the previous calendar year or month is missing.
- **DAX** · My [12 measures](DAX/DAX_Measures.txt) use distinct order counts, weighted margin, period comparisons and each product’s share of filtered sales.

## What I found

| Business question | Finding |
| --- | --- |
| What drove annual growth? | Sales grew 15.61% in 2025. Order count rose 13.01% and average order value rose 2.30%. |
| When did sales peak? | October 2025 reached ₹6.73 million, up 43.92% from September. November then fell 18.57%. |
| Which category led? | Electronics contributed 33.41% of sales, but its 19.07% margin was below the overall 25.11%. |
| Which categories were smallest? | Sports sold ₹10.91 million and Apparel ₹15.58 million. Apparel had the highest margin at 36.81%. |
| Which region led? | West sold ₹35.41 million across 9,146 orders. North had the highest average order value at ₹4,023.74. |
| Which products stood out? | Smart Watch led sales at ₹5.74 million, followed by Ergonomic Chair and Wireless Earbuds. Ergonomic Chair led gross profit at ₹1.58 million. |
| Did the top 10% generate 60%? | The top 10 of 100 products generated ₹38,496,542.85, or **34.81%**. That is 25.19 percentage points below 60%. |

## What I would do next

I would review stock coverage before October, test smaller discounts on Smart Watch and try bundling an Apparel accessory with a popular item. I would also compare West’s order volume with North’s basket size before rolling out a regional promotion. The [business brief](Documentation/Business_Insights.pdf) explains what I would track in each test.

## How to run

1. Download [Sales_Performance_Dashboard.pbix](Sales_Performance_Dashboard.pbix) and open it in Power BI Desktop. The imported data is already in the file. You can use the dashboard without a SQL connection or a CSV path.
2. Choose **2025**, **Oct**, **West** and **Electronics**. I get **251 orders** and **₹816,096.50** in sales. Clear the four slicers to return to all sales. The [setup guide](PowerBI/Setup_Guide.md) covers the optional CSV refresh and page layout.
3. To repeat the SQL analysis separately, set the CSV path in [Database_Setup.sql](SQL/Database_Setup.sql). Run that file in SSMS on SQL Server 2017 or later, then run [Data_Cleaning.sql](SQL/Data_Cleaning.sql) and [Sales_Analysis.sql](SQL/Sales_Analysis.sql).

**Validation**

I checked the embedded data, all 12 measures and the report visuals with BIcraft. I compared monthly totals, product shares and filtered results against the CSV and tested SQLite equivalents of the 15 SQL queries. I have yet to verify the file in Windows Power BI Desktop and run the scripts on Microsoft SQL Server.

## Author

[Vikas Pawar](https://github.com/VikasPawar9045) · Data Analyst
