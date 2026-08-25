# AdventureWorks 双渠道经营与盈利分析

这是一个面向数据分析、经营分析和 BI 岗位的作品项目。项目使用 Microsoft 官方发布的虚构样例数据库 `AdventureWorksDW2022`，分析网络直销（Internet）与经销商（Reseller）两个渠道的收入、基于样例标准成本的估算毛利、产品结构、折扣和区域表现，并把经过核对的主题数据交给可信 AI 数据分析工作台与 Power BI。

## 项目要回答的问题

> Adventure Works 的销售规模由哪些渠道、产品和区域贡献？高收入是否同时带来健康的估算毛利？哪些组合最值得优先调查？

## 正确的数据流程

```text
AdventureWorksDW2022
→ SQL口径、质量检查、视图与主题表
→ Pandas导出与哈希清单
→ Agent工作台：Spec / Quality / Analysis / Audit / Report
→ Power BI：经营总览 / 盈利诊断 / 区域分析
→ 项目报告、简历素材与面试讲解
```

## 重要边界

- 数据由 Microsoft 为演示目的构造，不是真实企业经营数据。
- 项目中的“毛利”是 `SalesAmount - TotalProductCost`；源字段反映样例中的产品成本口径，不等于经审计的实际销售成本。
- 数据没有退货事实，因此不能分析退货率；工作台输入中的 `returned` 固定为 `false`，只用于满足当前合同，并在报告中明确标注。
- 2010、2014为不完整年度；经销商渠道在2013年只覆盖到11月。年度比较必须说明覆盖范围。
- 观察性数据只能支持关联和优先调查方向，不能直接证明折扣、渠道或产品结构造成了利润变化。
- 事实表中的价格与收入按样例模型的统一报告金额解释，本项目展示时统一标为美元（USD）；不把 `CurrencyKey` 当作需要再次换算的交易币种。该判断来自同一产品在不同 `CurrencyKey` 下的单价一致且与产品目录价一致，仍属于样例库口径假设。

## 目录

```text
sql/            视图、质量检查和经营分析SQL
src/            导出和核验脚本
docs/           口径、数据字典和项目说明
powerbi/        最终PBIX、PBIT模板、DAX、建模说明和脱敏后的派生结果
reports/        最终中文报告与面试讲解
evidence/       SQL质量检查、导出清单与核心分析结果
```

## 已验证环境

- SQL Server 2022 Developer，本地默认实例：`localhost`
- 数据库：`AdventureWorksDW2022`
- Power BI Desktop

## 使用 Python 3.12 重新导出

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
$env:ADVENTUREWORKS_SQL_SERVER = "localhost"
$env:ADVENTUREWORKS_DATABASE = "AdventureWorksDW2022"
python .\src\export_analysis_data.py
```

原始 `.bak`、大体量 CSV、SQLite 运行库和重复生成物不进入 Git。请从 Microsoft 官方来源
获取 AdventureWorksDW2022，并按照 `sql/` 中的顺序建立视图和运行质量检查。

最终可直接查看的 BI 文件：

- `powerbi/AdventureWorks_经营分析.pbix`：包含本次分析页面的完整成品。
- `powerbi/AdventureWorks_经营分析模板.pbit`：体积更小、便于重新连接数据源的模板。

## 可核验成果

- [`evidence/quality_checks.txt`](evidence/quality_checks.txt)：121,253 行事实数据的重复、空值、孤儿键及源表/统一视图总额检查。
- [`evidence/export_manifest.json`](evidence/export_manifest.json)：导出文件的字段、行数、大小和 SHA-256 清单。
- [`evidence/core_analysis_results.txt`](evidence/core_analysis_results.txt)：渠道、月份、品类、折扣、负毛利 SKU 和区域的独立 SQL 结果。
- [`reports/workbench_standard_report.html`](reports/workbench_standard_report.html)：工作台 Standard 模式报告。

Power BI 使用与成果截图：

| 质量与模型 | 三页业务看板 |
|---|---|
| [Power Query 质量检查](evidence/powerbi/01_power_query_quality.png) | [经营总览](evidence/powerbi/03_business_overview.png) |
| [星型模型](evidence/powerbi/02_star_schema_model.png) | [盈利诊断](evidence/powerbi/04_profitability_diagnosis.png) · [区域分析](evidence/powerbi/05_territory_analysis.png) |

上述证据用于说明数据质量与数字来源；Power BI 页面仍需结合项目中的“估算毛利”、
不完整期间和非因果边界阅读。
