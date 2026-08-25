"""Export verified AdventureWorks analysis tables for the workbench and Power BI."""

import hashlib
import json
import os
from datetime import datetime, timezone
from pathlib import Path

import pandas as pd
import pyodbc


ROOT = Path(__file__).resolve().parents[1]
EXPORT_DIR = ROOT / "data" / "exports"
EVIDENCE_DIR = ROOT / "evidence"

SQL_SERVER = os.getenv("ADVENTUREWORKS_SQL_SERVER", "localhost")
DATABASE = os.getenv("ADVENTUREWORKS_DATABASE", "AdventureWorksDW2022")
CONNECTION_STRING = os.getenv(
    "ADVENTUREWORKS_CONNECTION_STRING",
    (
        "DRIVER={ODBC Driver 17 for SQL Server};"
        f"SERVER={SQL_SERVER};DATABASE={DATABASE};"
        "Trusted_Connection=yes;TrustServerCertificate=yes;"
    ),
)

EXPORTS = {
    "workbench_orders.csv": """
        SELECT
            order_id, order_date, channel, category,
            region_group, country, region, quantity,
            revenue, cost, returned, discount_amount,
            category_assignment_method
        FROM portfolio.vw_OrderSummaryWorkbench
        ORDER BY order_date, order_id
    """,
    "monthly_performance.csv": """
        SELECT * FROM portfolio.vw_MonthlyPerformance
        ORDER BY month_start, channel
    """,
    "product_profitability.csv": """
        SELECT * FROM portfolio.vw_ProductProfitability
        ORDER BY calendar_year, channel, category, subcategory, product_name
    """,
    "territory_performance.csv": """
        SELECT * FROM portfolio.vw_TerritoryPerformance
        ORDER BY country, region, channel
    """,
    "reseller_discount_band.csv": """
        SELECT * FROM portfolio.vw_ResellerDiscountBand
        ORDER BY CASE discount_band
            WHEN N'0%' THEN 1 WHEN N'0-2%' THEN 2
            WHEN N'2-5%' THEN 3 ELSE 4 END
    """,
    "fact_sales.csv": """
        SELECT * FROM portfolio.vw_SalesLineUnified
        ORDER BY order_date, sales_line_id
    """,
    "dim_date.csv": """
        SELECT DateKey, FullDateAlternateKey AS full_date,
               CalendarYear AS calendar_year,
               CalendarQuarter AS calendar_quarter,
               MonthNumberOfYear AS month_number,
               EnglishMonthName AS month_name
        FROM dbo.DimDate
        ORDER BY DateKey
    """,
    "dim_product.csv": """
        SELECT p.ProductKey, p.ProductAlternateKey,
               p.EnglishProductName AS product_name,
               COALESCE(ps.EnglishProductSubcategoryName,N'Uncategorized') AS subcategory,
               COALESCE(pc.EnglishProductCategoryName,N'Uncategorized') AS category,
               p.Color, p.ModelName
        FROM dbo.DimProduct AS p
        LEFT JOIN dbo.DimProductSubcategory AS ps
          ON p.ProductSubcategoryKey=ps.ProductSubcategoryKey
        LEFT JOIN dbo.DimProductCategory AS pc
          ON ps.ProductCategoryKey=pc.ProductCategoryKey
        ORDER BY p.ProductKey
    """,
    "dim_territory.csv": """
        SELECT SalesTerritoryKey,
               SalesTerritoryGroup AS territory_group,
               SalesTerritoryCountry AS country,
               SalesTerritoryRegion AS region
        FROM dbo.DimSalesTerritory
        ORDER BY SalesTerritoryKey
    """,
    "dim_promotion.csv": """
        SELECT PromotionKey,
               EnglishPromotionName AS promotion_name,
               DiscountPct AS promotion_discount_pct,
               EnglishPromotionType AS promotion_type,
               EnglishPromotionCategory AS promotion_category,
               StartDate AS start_date, EndDate AS end_date
        FROM dbo.DimPromotion
        ORDER BY PromotionKey
    """,
}


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def main() -> None:
    EXPORT_DIR.mkdir(parents=True, exist_ok=True)
    EVIDENCE_DIR.mkdir(parents=True, exist_ok=True)

    manifest = {
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "source_database": "AdventureWorksDW2022",
        "source_note": "Microsoft fictitious sample database",
        "files": [],
    }

    with pyodbc.connect(CONNECTION_STRING) as connection:
        for filename, query in EXPORTS.items():
            cursor = connection.cursor()
            cursor.execute(query)
            columns = [column[0] for column in cursor.description]
            frame = pd.DataFrame.from_records(
                (tuple(row) for row in cursor.fetchall()), columns=columns
            )
            path = EXPORT_DIR / filename
            frame.to_csv(path, index=False, encoding="utf-8-sig", float_format="%.6f")
            manifest["files"].append(
                {
                    "name": filename,
                    "rows": int(len(frame)),
                    "columns": list(frame.columns),
                    "bytes": path.stat().st_size,
                    "sha256": sha256(path),
                }
            )
            print(f"exported {filename}: {len(frame):,} rows")

    manifest_path = EVIDENCE_DIR / "export_manifest.json"
    manifest_path.write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    print(f"manifest: {manifest_path}")


if __name__ == "__main__":
    main()
