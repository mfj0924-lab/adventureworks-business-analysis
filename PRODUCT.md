# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Users

主要用户是招聘数据分析、经营分析或BI岗位的面试官，以及需要快速理解经营表现的业务管理者。作者本人需要通过该作品学习并解释从SQL口径、可信分析到BI表达的完整流程。

## Product Purpose

使用 Microsoft AdventureWorks 虚构样例数据，展示如何把双渠道销售数据转化为可复核的经营结论。成功不仅是做出图表，还包括指标口径明确、SQL与Power BI一致、结论有证据且不过度推断。

## Positioning

项目把 SQL 数据处理、Agent工作台的质量与证据审查、Power BI交互表达连接成一条可追溯链路，重点回答“结果为什么可以相信”，而不只是“能不能算出来”。

## Operating Context

本地 SQL Server 2022 Developer 保存 AdventureWorksDW2022；Power BI Desktop 使用导入模式建立星型模型；Agent工作台输出标准模式报告；最终产物用于个人作品网站、简历和面试讲解。

## Capabilities and Constraints

- 分析互联网直销与经销商渠道的收入、产品成本、估算毛利、折扣、产品和区域表现。
- 数据为虚构样例，不得包装成真实公司结论。
- `SalesAmount - TotalProductCost`只能称为估算毛利，不能称为净利润或经审计毛利。
- 数据没有真实退货事实；2010、2014及经销商2013存在不完整期间。
- Power BI页面使用简体中文；必要英文术语保留并在文档解释。

## Evidence on Hand

- SQL视图、质量检查与分析查询位于 `sql/`。
- 导出哈希与机器检查结果位于 `evidence/`。
- 工作台标准模式报告位于 `reports/workbench_standard_report.html`。
- 阶段分析结论位于 `reports/01_阶段分析结论.md`。
- Power BI模型、DAX和页面设计位于 `powerbi/`。

## Product Principles

- 先保证口径与关系正确，再追求视觉表现。
- 每个页面只回答一个经营问题。
- 事实、假设、建议和边界明确分开。
- 视觉突出异常和决策重点，不用颜色制造噪声。
- 所有关键总额必须能回到SQL与证据清单复核。

## Accessibility & Inclusion

使用简体中文、清晰标签和不依赖颜色单独传达意义的图表；金额、比例和负值必须有明确单位与格式。
