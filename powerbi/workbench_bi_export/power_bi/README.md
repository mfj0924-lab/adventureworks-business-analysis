# Power BI 使用方式

1. 在 Power BI Desktop 中选择“获取数据 → 文本/CSV”。
2. 导入 `business_overview.csv`、`monthly_trend.csv`、
   `period_comparison.csv` 和 `dimension_breakdowns.csv`。
3. 将各表中的收入、毛利设置为货币，将毛利率、退货率和相对变化设置为百分比。
4. 从 `measures.dax` 创建经营总览度量值。
5. 建议制作三个页面：经营总览、趋势与前后期对比、业务分组诊断。

这个数据包只包含聚合结果和审查后的 Claim（结论），不包含原始数据行。Explore
模式的结果仍是探索草稿；是否允许正式导出、是否需要当前报告审批，请查看
`export_manifest.json` 中的 `formal_export_allowed_by_mode`、
`formal_export_requires_current_approval` 和 `assurance_mode`。
