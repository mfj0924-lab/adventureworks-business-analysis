# AI 数据分析工作台：BI 数据包

这个压缩包用于把工作台已经计算并留存证据的经营分析结果交给 Power BI、Tableau、
Excel 或其他 BI 工具。它不会包含原始数据，也不会在导出时重新计算指标。

- `business_overview.csv`：经营总览
- `monthly_trend.csv`：月度趋势
- `period_comparison.csv`：前后期指标变化
- `dimension_breakdowns.csv`：地区、品类、渠道和客户类型分组
- `claims.csv`：分析结论及其审查状态
- `metric_dictionary.*`：指标口径
- `analysis_queries.sql`：本次确定性计算使用的 SQL
- `export_manifest.json`：来源产物、文件指纹、模式和输入合同
- `power_bi/`：Power BI 导入说明、DAX 度量值和主题

CSV 使用 UTF-8 BOM 以改善 Excel/Power BI 的中文识别。以 `= + - @` 等字符开头的
文本会加英文单引号，避免电子表格把业务文本误当公式执行。
