# KPI definition cards

Each card was filled in before the dashboard was built, so two people working separately would get the same number. Revenue for every card is `SUM(fact_sales[line_revenue])`: all orders including guests, no shipping, no return adjustments. Period: calendar years 2022 and 2023, with 2023 as the reporting year.

## 1. Blended ROAS (North Star)

| | |
|---|---|
| **Question** | How much revenue is recorded for each £1 spent on advertising? |
| **Formula** | Total revenue ÷ total ad spend, all platforms together |
| **DAX** | `DIVIDE(SUM(blended_roas_by_month[revenue]), SUM(blended_roas_by_month[ad_spend]))` |
| **Source** | `fact_sales[line_revenue]`, `fact_ad_spend_daily[cost]`, both filtered through `dim_date` |
| **Grain** | Item line (sales) and platform-day (spend), summed by month |
| **Filter rule** | Always blended, never split by platform: sales have no platform column |
| **Type** | Lagging · output · up is good |
| **Baseline / target** | 15.14x in 2023 · target 15.50x by Dec 2024 · stretch 16.00x |
| **Counter-metrics** | Revenue and sessions, so ROAS is not raised by cutting spend until sales fall |

## 2. Cost per order

| | |
|---|---|
| **Question** | How much ad spend does it take to get one order? |
| **Formula** | Total ad spend ÷ distinct orders, same period, all platforms |
| **DAX** | `DIVIDE([Total Ad Spend], SUM(orders_by_month[orders]))` |
| **Source** | `fact_ad_spend_daily[cost]`, `fact_sales[transaction_id]` |
| **Grain** | Distinct order and platform-day, reported by month |
| **Filter rule** | Distinct orders, not item rows; guests included; blended |
| **Type** | Lagging · output · down is good |
| **Baseline / target** | £1.64 in 2023 (£2.08 in 2022) · at or below the same month last year, since sales are seasonal · stretch £1.55 |
| **Counter-metric** | Order volume, so cost per order is not lowered by spending almost nothing |

## 3. Total ad spend

| | |
|---|---|
| **Question** | How much is Prism spending on advertising? |
| **Formula** | Google + Meta + RTB House cost |
| **DAX** | `SUM(blended_roas_by_month[ad_spend])` |
| **Source** | `fact_ad_spend_daily[cost]`, `fact_ad_spend_daily[platform]` |
| **Grain** | Platform per day |
| **Type** | Leading · input (the lever marketing controls) · down is good only if revenue holds |
| **Baseline / target** | ~£295k in 2023 · keep within £295k in 2024 while meeting the revenue target · stretch £285k |
| **Counter-metrics** | Revenue and blended ROAS |

## 4. CTR by platform

| | |
|---|---|
| **Question** | Which platform gets the most clicks for each time an ad is shown? |
| **Formula** | Total clicks ÷ total impressions, per platform, same period |
| **DAX** | `DIVIDE(SUM(ctr_by_platform_2022_2023[total_clicks]), SUM(ctr_by_platform_2022_2023[total_impressions]))` |
| **Source** | `fact_ad_spend_daily[clicks]`, `[impressions]`, `[platform]`, `[date]` |
| **Grain** | Platform per day, reported by year |
| **Filter rule** | Sum of clicks ÷ sum of impressions, never an average of daily CTRs. Not linked to sales. Meta starts July 2022 |
| **Type** | Leading · up is good |
| **Target** | Baseline only: CTR measures engagement, not profit |
| **Counter-metric** | Cost per order, so more clicks do not come at the cost of order efficiency |

## Reconciliation

Every KPI was calculated twice, once in BigQuery SQL and once in Power BI DAX (ROAS also in Excel).

| KPI | SQL | DAX | Result |
|---|---|---|---|
| Blended ROAS 2023 | 15.14x | 15.14x | Match (Excel: 15.14x) |
| Cost per order 2023 | £1.64 | £1.64 | Match |
| Total ad spend 2023 | £294,779.50 | £295K on card | Match, card rounds for display |
| CTR 2023 | Meta 3.87%, Google 1.79%, RTB House 1.49% | Same | Match |

A provisional 2023 ROAS baseline of 15.15x was corrected to 15.14x during cross-checking.

Sanity checks on every KPI: rates between 0 and 100%, denominator matches the card, no rows lost in a join, outliers checked but not deleted.
