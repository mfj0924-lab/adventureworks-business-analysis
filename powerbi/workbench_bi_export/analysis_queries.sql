-- business_overview.sql
SELECT
    COALESCE(SUM(revenue), 0) AS revenue,
    COALESCE(SUM(revenue - cost), 0) AS gross_profit,
    COUNT(*) AS orders,
    COALESCE(AVG(CASE WHEN returned THEN 1 ELSE 0 END), 0) AS return_rate
FROM dataset

-- business_insights_overview.sql
SELECT COALESCE(SUM(revenue), 0) AS revenue,
    COALESCE(SUM(revenue - cost), 0) AS gross_profit,
    CASE
        WHEN COALESCE(SUM(revenue), 0) = 0 THEN NULL
        ELSE SUM(revenue - cost) / SUM(revenue)
    END AS gross_margin,
    COUNT(*) AS orders,
    COALESCE(AVG(CASE WHEN returned THEN 1 ELSE 0 END), 0) AS return_rate FROM dataset

-- business_insights_monthly_trend.sql
SELECT
    strftime(TRY_CAST(order_date AS DATE), '%Y-%m') AS month,
    COALESCE(SUM(revenue), 0) AS revenue,
    COALESCE(SUM(revenue - cost), 0) AS gross_profit,
    CASE
        WHEN COALESCE(SUM(revenue), 0) = 0 THEN NULL
        ELSE SUM(revenue - cost) / SUM(revenue)
    END AS gross_margin,
    COUNT(*) AS orders,
    COALESCE(AVG(CASE WHEN returned THEN 1 ELSE 0 END), 0) AS return_rate
FROM dataset
WHERE TRY_CAST(order_date AS DATE) IS NOT NULL
GROUP BY 1
ORDER BY 1 ASC

-- business_insights_period_comparison.sql
SELECT
    CASE
        WHEN TRY_CAST(order_date AS DATE) < TRY_CAST(? AS DATE) THEN 'earlier'
        ELSE 'later'
    END AS comparison_period,
    COALESCE(SUM(revenue), 0) AS revenue,
    COALESCE(SUM(revenue - cost), 0) AS gross_profit,
    CASE
        WHEN COALESCE(SUM(revenue), 0) = 0 THEN NULL
        ELSE SUM(revenue - cost) / SUM(revenue)
    END AS gross_margin,
    COUNT(*) AS orders,
    COALESCE(AVG(CASE WHEN returned THEN 1 ELSE 0 END), 0) AS return_rate
FROM dataset
WHERE TRY_CAST(order_date AS DATE) IS NOT NULL
GROUP BY 1
ORDER BY CASE comparison_period WHEN 'earlier' THEN 1 ELSE 2 END

-- business_insights_by_region.sql
SELECT
    "region" AS dimension_value,
    COALESCE(SUM(revenue), 0) AS revenue,
    COALESCE(SUM(revenue - cost), 0) AS gross_profit,
    CASE
        WHEN COALESCE(SUM(revenue), 0) = 0 THEN NULL
        ELSE SUM(revenue - cost) / SUM(revenue)
    END AS gross_margin,
    COUNT(*) AS orders,
    COALESCE(AVG(CASE WHEN returned THEN 1 ELSE 0 END), 0) AS return_rate
FROM dataset
GROUP BY "region"
ORDER BY revenue DESC, COALESCE(CAST("region" AS VARCHAR), '') ASC

-- business_insights_by_category.sql
SELECT
    "category" AS dimension_value,
    COALESCE(SUM(revenue), 0) AS revenue,
    COALESCE(SUM(revenue - cost), 0) AS gross_profit,
    CASE
        WHEN COALESCE(SUM(revenue), 0) = 0 THEN NULL
        ELSE SUM(revenue - cost) / SUM(revenue)
    END AS gross_margin,
    COUNT(*) AS orders,
    COALESCE(AVG(CASE WHEN returned THEN 1 ELSE 0 END), 0) AS return_rate
FROM dataset
GROUP BY "category"
ORDER BY revenue DESC, COALESCE(CAST("category" AS VARCHAR), '') ASC

-- business_insights_by_channel.sql
SELECT
    "channel" AS dimension_value,
    COALESCE(SUM(revenue), 0) AS revenue,
    COALESCE(SUM(revenue - cost), 0) AS gross_profit,
    CASE
        WHEN COALESCE(SUM(revenue), 0) = 0 THEN NULL
        ELSE SUM(revenue - cost) / SUM(revenue)
    END AS gross_margin,
    COUNT(*) AS orders,
    COALESCE(AVG(CASE WHEN returned THEN 1 ELSE 0 END), 0) AS return_rate
FROM dataset
GROUP BY "channel"
ORDER BY revenue DESC, COALESCE(CAST("channel" AS VARCHAR), '') ASC
