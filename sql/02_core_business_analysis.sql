USE AdventureWorksDW2022;
GO
SET NOCOUNT ON;

-- A1 整体与渠道：规模是否转化为估算毛利
WITH Channel AS (
    SELECT
        channel,
        COUNT(DISTINCT order_id) AS orders,
        SUM(quantity) AS units,
        SUM(revenue) AS revenue,
        SUM(cost) AS cost,
        SUM(estimated_gross_profit) AS estimated_gross_profit
    FROM portfolio.vw_SalesLineUnified
    GROUP BY channel
)
SELECT
    channel,
    orders,
    units,
    CAST(revenue AS decimal(19,2)) AS revenue,
    CAST(revenue / SUM(revenue) OVER () AS decimal(12,6)) AS revenue_share,
    CAST(estimated_gross_profit AS decimal(19,2)) AS estimated_gross_profit,
    CAST(estimated_gross_profit / SUM(estimated_gross_profit) OVER () AS decimal(12,6)) AS gross_profit_share,
    CAST(estimated_gross_profit / NULLIF(revenue,0) AS decimal(12,6)) AS estimated_gross_margin
FROM Channel
ORDER BY revenue DESC;

-- A2 月度趋势与环比
WITH Monthly AS (
    SELECT
        month_start,
        channel,
        revenue,
        estimated_gross_profit,
        estimated_gross_margin
    FROM portfolio.vw_MonthlyPerformance
), Compared AS (
    SELECT
        *,
        LAG(revenue) OVER (PARTITION BY channel ORDER BY month_start) AS previous_revenue,
        LAG(estimated_gross_profit) OVER (PARTITION BY channel ORDER BY month_start) AS previous_gross_profit
    FROM Monthly
)
SELECT
    month_start,
    channel,
    revenue,
    estimated_gross_profit,
    estimated_gross_margin,
    CAST((revenue-previous_revenue)/NULLIF(previous_revenue,0) AS decimal(12,6)) AS revenue_mom,
    CAST((estimated_gross_profit-previous_gross_profit)/NULLIF(ABS(previous_gross_profit),0) AS decimal(12,6)) AS gross_profit_mom
FROM Compared
ORDER BY channel, month_start;

-- A3 渠道×品类
SELECT
    s.channel,
    pc.EnglishProductCategoryName AS category,
    COUNT(DISTINCT s.order_id) AS orders,
    SUM(s.quantity) AS units,
    CAST(SUM(s.revenue) AS decimal(19,2)) AS revenue,
    CAST(SUM(s.estimated_gross_profit) AS decimal(19,2)) AS estimated_gross_profit,
    CAST(SUM(s.estimated_gross_profit)/NULLIF(SUM(s.revenue),0) AS decimal(12,6)) AS estimated_gross_margin
FROM portfolio.vw_SalesLineUnified AS s
JOIN dbo.DimProduct AS p ON s.ProductKey=p.ProductKey
LEFT JOIN dbo.DimProductSubcategory AS ps ON p.ProductSubcategoryKey=ps.ProductSubcategoryKey
LEFT JOIN dbo.DimProductCategory AS pc ON ps.ProductCategoryKey=pc.ProductCategoryKey
GROUP BY s.channel,pc.EnglishProductCategoryName
ORDER BY s.channel,revenue DESC;

-- A4 经销商年度×品类：定位2013转负
SELECT
    calendar_year,
    category,
    CAST(SUM(revenue) AS decimal(19,2)) AS revenue,
    CAST(SUM(estimated_gross_profit) AS decimal(19,2)) AS estimated_gross_profit,
    CAST(SUM(estimated_gross_profit)/NULLIF(SUM(revenue),0) AS decimal(12,6)) AS estimated_gross_margin
FROM portfolio.vw_ProductProfitability
WHERE channel=N'Reseller'
GROUP BY calendar_year,category
ORDER BY calendar_year,revenue DESC;

-- A5 经销商折扣档：只说明关联，不直接声称因果
SELECT *
FROM portfolio.vw_ResellerDiscountBand
ORDER BY CASE discount_band WHEN N'0%' THEN 1 WHEN N'0-2%' THEN 2 WHEN N'2-5%' THEN 3 ELSE 4 END;

-- A6 2013经销商亏损产品TOP15
WITH LossProducts AS (
    SELECT
        category,
        subcategory,
        ProductKey,
        product_name,
        units,
        revenue,
        estimated_gross_profit,
        discount_amount,
        ROW_NUMBER() OVER (ORDER BY estimated_gross_profit ASC, ProductKey) AS loss_rank
    FROM portfolio.vw_ProductProfitability
    WHERE channel=N'Reseller'
      AND calendar_year=2013
      AND estimated_gross_profit<0
)
SELECT * FROM LossProducts WHERE loss_rank<=15 ORDER BY loss_rank;

-- A7 2013经销商区域
SELECT
    t.SalesTerritoryCountry AS country,
    t.SalesTerritoryRegion AS region,
    CAST(SUM(s.revenue) AS decimal(19,2)) AS revenue,
    CAST(SUM(s.estimated_gross_profit) AS decimal(19,2)) AS estimated_gross_profit,
    CAST(SUM(s.estimated_gross_profit)/NULLIF(SUM(s.revenue),0) AS decimal(12,6)) AS estimated_gross_margin
FROM portfolio.vw_SalesLineUnified AS s
JOIN dbo.DimSalesTerritory AS t ON s.SalesTerritoryKey=t.SalesTerritoryKey
WHERE s.channel=N'Reseller' AND YEAR(s.order_date)=2013
GROUP BY t.SalesTerritoryCountry,t.SalesTerritoryRegion
ORDER BY estimated_gross_profit ASC;

-- A8 双渠道区域表现：防止把渠道结构误判为地区原因
SELECT *
FROM portfolio.vw_TerritoryPerformance
ORDER BY country,region,channel;
