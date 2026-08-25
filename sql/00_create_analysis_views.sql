USE AdventureWorksDW2022;
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'portfolio')
    EXEC(N'CREATE SCHEMA portfolio AUTHORIZATION dbo;');
GO

CREATE OR ALTER VIEW portfolio.vw_SalesLineUnified
AS
    SELECT
        CONCAT(N'Internet-', f.SalesOrderNumber, N'-', f.SalesOrderLineNumber) AS sales_line_id,
        CONCAT(N'Internet-', f.SalesOrderNumber) AS order_id,
        N'Internet' AS channel,
        f.SalesOrderNumber,
        f.SalesOrderLineNumber,
        f.OrderDateKey,
        CAST(f.OrderDate AS date) AS order_date,
        f.ProductKey,
        f.CustomerKey,
        CAST(NULL AS int) AS ResellerKey,
        f.SalesTerritoryKey,
        f.PromotionKey,
        CAST(f.OrderQuantity AS int) AS quantity,
        CAST(f.UnitPrice AS decimal(19,4)) AS unit_price,
        CAST(f.UnitPriceDiscountPct AS decimal(12,6)) AS discount_rate,
        CAST(f.DiscountAmount AS decimal(19,4)) AS discount_amount,
        CAST(f.SalesAmount AS decimal(19,4)) AS revenue,
        CAST(f.TotalProductCost AS decimal(19,4)) AS cost,
        CAST(f.SalesAmount - f.TotalProductCost AS decimal(19,4)) AS estimated_gross_profit,
        CAST(f.TaxAmt AS decimal(19,4)) AS tax_amount,
        CAST(f.Freight AS decimal(19,4)) AS freight_amount
    FROM dbo.FactInternetSales AS f

    UNION ALL

    SELECT
        CONCAT(N'Reseller-', f.SalesOrderNumber, N'-', f.SalesOrderLineNumber),
        CONCAT(N'Reseller-', f.SalesOrderNumber),
        N'Reseller',
        f.SalesOrderNumber,
        f.SalesOrderLineNumber,
        f.OrderDateKey,
        CAST(f.OrderDate AS date),
        f.ProductKey,
        CAST(NULL AS int),
        f.ResellerKey,
        f.SalesTerritoryKey,
        f.PromotionKey,
        CAST(f.OrderQuantity AS int),
        CAST(f.UnitPrice AS decimal(19,4)),
        CAST(f.UnitPriceDiscountPct AS decimal(12,6)),
        CAST(f.DiscountAmount AS decimal(19,4)),
        CAST(f.SalesAmount AS decimal(19,4)),
        CAST(f.TotalProductCost AS decimal(19,4)),
        CAST(f.SalesAmount - f.TotalProductCost AS decimal(19,4)),
        CAST(f.TaxAmt AS decimal(19,4)),
        CAST(f.Freight AS decimal(19,4))
    FROM dbo.FactResellerSales AS f;
GO

CREATE OR ALTER VIEW portfolio.vw_OrderSummaryWorkbench
AS
    WITH Enriched AS (
        SELECT
            s.*,
            COALESCE(pc.EnglishProductCategoryName, N'Uncategorized') AS category,
            t.SalesTerritoryGroup AS region_group,
            t.SalesTerritoryCountry AS country,
            t.SalesTerritoryRegion AS region
        FROM portfolio.vw_SalesLineUnified AS s
        LEFT JOIN dbo.DimProduct AS p ON s.ProductKey = p.ProductKey
        LEFT JOIN dbo.DimProductSubcategory AS ps
            ON p.ProductSubcategoryKey = ps.ProductSubcategoryKey
        LEFT JOIN dbo.DimProductCategory AS pc
            ON ps.ProductCategoryKey = pc.ProductCategoryKey
        LEFT JOIN dbo.DimSalesTerritory AS t
            ON s.SalesTerritoryKey = t.SalesTerritoryKey
    ),
    CategorySales AS (
        SELECT channel, order_id, category, SUM(revenue) AS category_revenue
        FROM Enriched
        GROUP BY channel, order_id, category
    ),
    RankedCategory AS (
        SELECT
            channel,
            order_id,
            category,
            ROW_NUMBER() OVER (
                PARTITION BY channel, order_id
                ORDER BY category_revenue DESC, category ASC
            ) AS rn
        FROM CategorySales
    ),
    Orders AS (
        SELECT
            channel,
            order_id,
            MIN(order_date) AS order_date,
            MAX(region_group) AS region_group,
            MAX(country) AS country,
            MAX(region) AS region,
            SUM(quantity) AS quantity,
            SUM(revenue) AS revenue,
            SUM(cost) AS cost,
            SUM(discount_amount) AS discount_amount
        FROM Enriched
        GROUP BY channel, order_id
    )
    SELECT
        o.order_id,
        o.order_date,
        o.channel,
        rc.category,
        o.region_group,
        o.country,
        o.region,
        o.quantity,
        CAST(o.revenue AS decimal(19,4)) AS revenue,
        CAST(o.cost AS decimal(19,4)) AS cost,
        CAST(o.revenue - o.cost AS decimal(19,4)) AS estimated_gross_profit,
        CAST((o.revenue - o.cost) / NULLIF(o.revenue, 0) AS decimal(12,6)) AS estimated_gross_margin,
        CAST(o.discount_amount AS decimal(19,4)) AS discount_amount,
        CAST(0 AS bit) AS returned,
        N'highest order revenue category' AS category_assignment_method
    FROM Orders AS o
    LEFT JOIN RankedCategory AS rc
        ON o.channel = rc.channel
       AND o.order_id = rc.order_id
       AND rc.rn = 1;
GO

CREATE OR ALTER VIEW portfolio.vw_MonthlyPerformance
AS
    SELECT
        DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1) AS month_start,
        channel,
        COUNT(DISTINCT order_id) AS orders,
        SUM(quantity) AS units,
        CAST(SUM(revenue) AS decimal(19,2)) AS revenue,
        CAST(SUM(cost) AS decimal(19,2)) AS cost,
        CAST(SUM(estimated_gross_profit) AS decimal(19,2)) AS estimated_gross_profit,
        CAST(SUM(estimated_gross_profit) / NULLIF(SUM(revenue), 0) AS decimal(12,6)) AS estimated_gross_margin,
        CAST(SUM(discount_amount) AS decimal(19,2)) AS discount_amount
    FROM portfolio.vw_SalesLineUnified
    GROUP BY DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1), channel;
GO

CREATE OR ALTER VIEW portfolio.vw_ProductProfitability
AS
    SELECT
        YEAR(s.order_date) AS calendar_year,
        s.channel,
        COALESCE(pc.EnglishProductCategoryName, N'Uncategorized') AS category,
        COALESCE(ps.EnglishProductSubcategoryName, N'Uncategorized') AS subcategory,
        p.ProductKey,
        p.EnglishProductName AS product_name,
        COUNT(DISTINCT s.order_id) AS orders,
        SUM(s.quantity) AS units,
        CAST(SUM(s.revenue) AS decimal(19,2)) AS revenue,
        CAST(SUM(s.cost) AS decimal(19,2)) AS cost,
        CAST(SUM(s.estimated_gross_profit) AS decimal(19,2)) AS estimated_gross_profit,
        CAST(SUM(s.estimated_gross_profit) / NULLIF(SUM(s.revenue), 0) AS decimal(12,6)) AS estimated_gross_margin,
        CAST(SUM(s.discount_amount) AS decimal(19,2)) AS discount_amount
    FROM portfolio.vw_SalesLineUnified AS s
    JOIN dbo.DimProduct AS p ON s.ProductKey = p.ProductKey
    LEFT JOIN dbo.DimProductSubcategory AS ps
        ON p.ProductSubcategoryKey = ps.ProductSubcategoryKey
    LEFT JOIN dbo.DimProductCategory AS pc
        ON ps.ProductCategoryKey = pc.ProductCategoryKey
    GROUP BY
        YEAR(s.order_date), s.channel,
        COALESCE(pc.EnglishProductCategoryName, N'Uncategorized'),
        COALESCE(ps.EnglishProductSubcategoryName, N'Uncategorized'),
        p.ProductKey, p.EnglishProductName;
GO

CREATE OR ALTER VIEW portfolio.vw_TerritoryPerformance
AS
    SELECT
        s.channel,
        t.SalesTerritoryGroup AS territory_group,
        t.SalesTerritoryCountry AS country,
        t.SalesTerritoryRegion AS region,
        COUNT(DISTINCT s.order_id) AS orders,
        SUM(s.quantity) AS units,
        CAST(SUM(s.revenue) AS decimal(19,2)) AS revenue,
        CAST(SUM(s.cost) AS decimal(19,2)) AS cost,
        CAST(SUM(s.estimated_gross_profit) AS decimal(19,2)) AS estimated_gross_profit,
        CAST(SUM(s.estimated_gross_profit) / NULLIF(SUM(s.revenue), 0) AS decimal(12,6)) AS estimated_gross_margin
    FROM portfolio.vw_SalesLineUnified AS s
    JOIN dbo.DimSalesTerritory AS t
        ON s.SalesTerritoryKey = t.SalesTerritoryKey
    GROUP BY
        s.channel,
        t.SalesTerritoryGroup,
        t.SalesTerritoryCountry,
        t.SalesTerritoryRegion;
GO

CREATE OR ALTER VIEW portfolio.vw_ResellerDiscountBand
AS
    SELECT
        CASE
            WHEN discount_rate = 0 THEN N'0%'
            WHEN discount_rate <= 0.02 THEN N'0-2%'
            WHEN discount_rate <= 0.05 THEN N'2-5%'
            ELSE N'>5%'
        END AS discount_band,
        COUNT(*) AS sales_lines,
        COUNT(DISTINCT order_id) AS orders,
        SUM(quantity) AS units,
        CAST(SUM(revenue) AS decimal(19,2)) AS revenue,
        CAST(SUM(cost) AS decimal(19,2)) AS cost,
        CAST(SUM(estimated_gross_profit) AS decimal(19,2)) AS estimated_gross_profit,
        CAST(SUM(estimated_gross_profit) / NULLIF(SUM(revenue), 0) AS decimal(12,6)) AS estimated_gross_margin,
        CAST(SUM(discount_amount) AS decimal(19,2)) AS discount_amount
    FROM portfolio.vw_SalesLineUnified
    WHERE channel = N'Reseller'
    GROUP BY
        CASE
            WHEN discount_rate = 0 THEN N'0%'
            WHEN discount_rate <= 0.02 THEN N'0-2%'
            WHEN discount_rate <= 0.05 THEN N'2-5%'
            ELSE N'>5%'
        END;
GO

-- Power BI dimensions are flattened deliberately so the semantic model stays
-- a simple star schema instead of exposing the source warehouse snowflake.
CREATE OR ALTER VIEW portfolio.vw_DimDate
AS
    SELECT
        DateKey,
        FullDateAlternateKey AS full_date,
        CalendarYear AS calendar_year,
        CalendarQuarter AS calendar_quarter,
        MonthNumberOfYear AS month_number,
        EnglishMonthName AS month_name,
        LEFT(EnglishMonthName, 3) AS month_short_name,
        CONCAT(CalendarYear, N'-', RIGHT(CONCAT(N'0', MonthNumberOfYear), 2)) AS year_month,
        (CalendarYear * 100) + MonthNumberOfYear AS year_month_sort,
        DayNumberOfWeek AS day_number_of_week,
        EnglishDayNameOfWeek AS day_name_of_week
    FROM dbo.DimDate
    WHERE DateKey BETWEEN 20100101 AND 20141231;
GO

CREATE OR ALTER VIEW portfolio.vw_DimProduct
AS
    SELECT
        p.ProductKey,
        p.ProductAlternateKey AS product_code,
        p.EnglishProductName AS product_name,
        COALESCE(ps.EnglishProductSubcategoryName, N'Uncategorized') AS subcategory,
        COALESCE(pc.EnglishProductCategoryName, N'Uncategorized') AS category,
        p.Color AS color,
        p.ModelName AS model_name
    FROM dbo.DimProduct AS p
    LEFT JOIN dbo.DimProductSubcategory AS ps
        ON p.ProductSubcategoryKey = ps.ProductSubcategoryKey
    LEFT JOIN dbo.DimProductCategory AS pc
        ON ps.ProductCategoryKey = pc.ProductCategoryKey;
GO

CREATE OR ALTER VIEW portfolio.vw_DimTerritory
AS
    SELECT
        SalesTerritoryKey,
        SalesTerritoryGroup AS territory_group,
        SalesTerritoryCountry AS country,
        SalesTerritoryRegion AS region
    FROM dbo.DimSalesTerritory;
GO

CREATE OR ALTER VIEW portfolio.vw_DimPromotion
AS
    SELECT
        PromotionKey,
        EnglishPromotionName AS promotion_name,
        DiscountPct AS promotion_discount_pct,
        EnglishPromotionType AS promotion_type,
        EnglishPromotionCategory AS promotion_category,
        StartDate AS start_date,
        EndDate AS end_date
    FROM dbo.DimPromotion;
GO
