USE AdventureWorksDW2022;
GO
SET NOCOUNT ON;

-- Q1: 源表与统一视图行数是否守恒
SELECT
    (SELECT COUNT_BIG(*) FROM dbo.FactInternetSales)
      + (SELECT COUNT_BIG(*) FROM dbo.FactResellerSales) AS source_rows,
    (SELECT COUNT_BIG(*) FROM portfolio.vw_SalesLineUnified) AS unified_rows;

-- Q2: 明细键和订单主题表键是否唯一；结果应为0行
SELECT sales_line_id, COUNT(*) AS duplicate_count
FROM portfolio.vw_SalesLineUnified
GROUP BY sales_line_id
HAVING COUNT(*) > 1;

SELECT order_id, COUNT(*) AS duplicate_count
FROM portfolio.vw_OrderSummaryWorkbench
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Q3: 必填字段缺失与异常数值
SELECT
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) AS missing_order_id,
    SUM(CASE WHEN order_date IS NULL THEN 1 ELSE 0 END) AS missing_order_date,
    SUM(CASE WHEN ProductKey IS NULL THEN 1 ELSE 0 END) AS missing_product_key,
    SUM(CASE WHEN SalesTerritoryKey IS NULL THEN 1 ELSE 0 END) AS missing_territory_key,
    SUM(CASE WHEN quantity <= 0 THEN 1 ELSE 0 END) AS non_positive_quantity,
    SUM(CASE WHEN revenue < 0 THEN 1 ELSE 0 END) AS negative_revenue,
    SUM(CASE WHEN cost < 0 THEN 1 ELSE 0 END) AS negative_cost
FROM portfolio.vw_SalesLineUnified;

-- Q4: 维度关联完整性；所有orphan数量应为0
SELECT
    SUM(CASE WHEN p.ProductKey IS NULL THEN 1 ELSE 0 END) AS orphan_product,
    SUM(CASE WHEN d.DateKey IS NULL THEN 1 ELSE 0 END) AS orphan_date,
    SUM(CASE WHEN t.SalesTerritoryKey IS NULL THEN 1 ELSE 0 END) AS orphan_territory,
    SUM(CASE WHEN pr.PromotionKey IS NULL THEN 1 ELSE 0 END) AS orphan_promotion
FROM portfolio.vw_SalesLineUnified AS s
LEFT JOIN dbo.DimProduct AS p ON s.ProductKey = p.ProductKey
LEFT JOIN dbo.DimDate AS d ON s.OrderDateKey = d.DateKey
LEFT JOIN dbo.DimSalesTerritory AS t ON s.SalesTerritoryKey = t.SalesTerritoryKey
LEFT JOIN dbo.DimPromotion AS pr ON s.PromotionKey = pr.PromotionKey;

-- Q5: 日期键与事实日期是否一致
SELECT COUNT(*) AS mismatched_order_dates
FROM portfolio.vw_SalesLineUnified AS s
JOIN dbo.DimDate AS d ON s.OrderDateKey = d.DateKey
WHERE s.order_date <> d.FullDateAlternateKey;

-- Q6: 统一视图与源表金额守恒
SELECT
    CAST((SELECT SUM(SalesAmount) FROM dbo.FactInternetSales)
       + (SELECT SUM(SalesAmount) FROM dbo.FactResellerSales) AS decimal(19,2)) AS source_revenue,
    CAST((SELECT SUM(revenue) FROM portfolio.vw_SalesLineUnified) AS decimal(19,2)) AS unified_revenue,
    CAST((SELECT SUM(TotalProductCost) FROM dbo.FactInternetSales)
       + (SELECT SUM(TotalProductCost) FROM dbo.FactResellerSales) AS decimal(19,2)) AS source_cost,
    CAST((SELECT SUM(cost) FROM portfolio.vw_SalesLineUnified) AS decimal(19,2)) AS unified_cost;

-- Q7: 数据覆盖范围；用于识别不完整年度
SELECT
    channel,
    MIN(order_date) AS min_date,
    MAX(order_date) AS max_date,
    COUNT(DISTINCT DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1)) AS covered_months
FROM portfolio.vw_SalesLineUnified
GROUP BY channel;
