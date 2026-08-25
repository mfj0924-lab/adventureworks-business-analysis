# 指标字典

这些口径与工作台当前确定性经营分析使用的计算保持一致。

| 指标 | 中文 | 定义 | 公式 | 单位 | 注意事项 |
|---|---|---|---|---|---|
| `revenue` | 收入 | 所有物理数据行的收入合计。 | `SUM(revenue)` | `currency` | 币种来自输入合同声明；工作台不会自动换算币种。 |
| `gross_profit` | 毛利 | 收入减去成本后的合计。 | `SUM(revenue - cost)` | `currency` | 这里不包含输入数据未提供的税费、履约费或其他费用。 |
| `gross_margin` | 毛利率 | 毛利占收入的比例。 | `SUM(revenue - cost) / SUM(revenue)` | `ratio` | 收入为零时结果为空，避免无意义的除零值。 |
| `orders` | 订单行数 | 输入数据中的物理行数。 | `COUNT(*)` | `count` | 只有输入合同声明并验证一行一单时，才能解释为订单数。 |
| `return_rate` | 退货率 | 标记为退货的数据行占全部物理行的比例。 | `AVG(CASE WHEN returned THEN 1 ELSE 0 END)` | `ratio` | 它是行级退货率；是否等同订单退货率取决于数据粒度。 |
