# Marketing KPI dashboard in Power BI: ROAS, cost per order and CTR

**In 2023 the retailer spent 20% less on ads and still grew revenue by almost 4%. Every £1 of ad spend brought in £15.14 of sales, up from £11.64. I pulled the data with SQL in BigQuery, modelled it in Power BI and wrote the DAX behind a one-page dashboard for the Head of Marketing.**

| | |
|---|---|
| **Skills** | SQL (Google BigQuery), Power BI, DAX, data modelling, KPI design, checking results |
| **Data** | Star schema of daily sales and daily ad spend across Google, Meta and RTB House, 2022 to 2023 |
| **Result** | One-page dashboard of 4 KPIs, 16 DAX measures, KPI definition cards and a recommendation |
| **Context** | iO-Sphere data analyst placement, November 2026. I was team owner and wrote all the SQL, built the Power BI model, wrote the DAX and designed the dashboard |

![Power BI dashboard: four KPI cards, monthly ROAS line chart and CTR by platform](screenshots/dashboard.png)

## The question

The Head of Marketing asked: **"Which channels and platforms pay for themselves?"**

The data can't answer that directly. Sales rows have no platform column, so revenue can't be tied to Google, Meta or RTB House. Rather than show a platform ROAS that would be made up, we measured what the data does support: how efficient advertising is overall, and how each platform performs on engagement. Then we said what tracking would be needed to answer the full question.

## Results

| KPI | 2022 | 2023 | Change |
|---|---|---|---|
| Blended ROAS (revenue ÷ ad spend) | 11.64x | 15.14x | **▲ 30.1%** |
| Cost per order | £2.08 | £1.64 | **▼ 21.0%** |
| Total ad spend | £369,547 | £294,780 | ▼ 20.2% |
| Overall CTR | 1.96% | 2.50% | ▲ 27.7% |

| CTR by platform | 2022 | 2023 |
|---|---|---|
| Meta | 2.99%* | **3.87%** |
| Google | 1.90% | 1.79% |
| RTB House | 1.46% | 1.49% |

\*Meta data starts in July 2022.

- **Spend fell, sales didn't.** 2023 revenue was £4,462,446 on £294,780 of ads.
- **ROAS climbed through 2023** and peaked in December. In 2022 it fell from July onwards, the month Meta data begins. That timing is a lead to check, not proof of cause.
- **Meta led CTR in both years** and grew the most. Google was the only platform to fall.

**Recommendation:** set up attribution tracking that links ad clicks to purchases. That gives click-to-purchase conversion rate, ROAS and cost per order for each platform, which is what's needed to move budget between them. Until then, CTR shouldn't be used to decide budget: a click is not a sale.

## How it works

![Metric tree: blended ROAS splits into revenue (orders × AOV) and ad spend (Google + Meta + RTB House)](screenshots/metric-tree.png)

<details>
<summary><b>SQL in BigQuery</b></summary>

Queries in [`sql/`](sql/). Four CSV exports fed the Power BI model:

| Query | Output | What it holds |
|---|---|---|
| [`01_blended_roas_by_month.sql`](sql/01_blended_roas_by_month.sql) | `blended_roas_by_month.csv` | Monthly revenue, ad spend and ROAS |
| [`02_orders_by_month.sql`](sql/02_orders_by_month.sql) | `orders_by_month.csv` | Distinct orders per month |
| [`03_ctr_by_platform.sql`](sql/03_ctr_by_platform.sql) | `ctr_by_platform_2022_2023.csv` | Clicks, impressions and CTR by platform and year |
| [`04_dim_date.sql`](sql/04_dim_date.sql) | `dim_date.csv` | Calendar table |

- **Summed before joining.** Sales and ad spend are each grouped by month in a subquery before the join. Joining the raw tables would repeat sales rows once per ad-spend row and inflate revenue.
- **Orders counted once.** `fact_sales` has one row per item, so orders use `COUNT(DISTINCT transaction_id)`.
- **CTR from totals.** Clicks and impressions are exported as totals so CTR is a true weighted rate, not an average of daily percentages.
- `SAFE_DIVIDE()` guards against division by zero.

</details>

<details>
<summary><b>Power BI model and DAX</b></summary>

All 16 measures, exported from the model: [`dax/measures.dax`](dax/measures.dax).

**Model**
- `Dim_Year = DISTINCT(dim_date[year])` drives the year slicer and filters both the date table and the platform CTR table.
- One-to-many relationships, single-direction filtering. No many-to-many links and no fact-to-fact joins, since the monthly and yearly tables are at different grains.
- Measures live in their own `KPI_Measures` table.

**Measures**, four for each KPI:

| Core | Previous year | % change | Card label |
|---|---|---|---|
| Blended ROAS | ROAS PY | ROAS Change | ROAS Change Label |
| Cost per Order | Cost per Order PY | Cost per Order Change | Cost per Order Change Label |
| Total Ad Spend | Ad Spend PY | Ad Spend Change | Ad Spend Change Label |
| CTR | CTR PY | CTR Change | CTR Change Label |

```dax
ROAS PY =
CALCULATE(
    [Blended ROAS],
    Dim_Year[year] = SELECTEDVALUE(Dim_Year[year]) - 1
)
```

Ratios are always rebuilt from totals (`DIVIDE(SUM(revenue), SUM(ad_spend))`), never averaged from monthly ROAS, which would give a quiet month the same weight as December.

</details>

<details>
<summary><b>Dashboard design</b></summary>

![Hand sketch of the dashboard layout before building](screenshots/dashboard-sketch.png)

- The title states the answer, not the topic. So do both chart titles.
- Every card shows last year's figure and the change, with ▲/▼ arrows as well as colour.
- The year slicer filters the four cards only. Both charts keep 2022 and 2023 side by side.
- Axes start at zero, months sort Jan to Dec by `month_num`, and the line chart has markers and no smoothing.
- A caveat on the page says ROAS is blended and why.
- Alt text on every chart, card and the slicer.

KPI definition cards (formula, grain, filters, target, owner, counter-metric) and the SQL-vs-DAX reconciliation: [`docs/kpi-definitions.md`](docs/kpi-definitions.md).

</details>

<details>
<summary><b>Checks and limits</b></summary>

**Checks**
- Every KPI was calculated in both SQL and DAX and matched; ROAS also in Excel. Results in [`docs/kpi-definitions.md`](docs/kpi-definitions.md#reconciliation).
- Corrected a provisional 2023 ROAS baseline from 15.15x to 15.14x after cross-checking.
- Replaced bidirectional relationships with single-direction ones, so filters only flow from the dimension tables.

**Limits**
- Sales can't be attributed to a platform, so ROAS and cost per order are blended only.
- Revenue excludes shipping and isn't adjusted for returns, so ROAS measures sales per £1, not profit.
- Meta data starts in July 2022, so its 2022 CTR covers half a year.
- CTR shows engagement. It doesn't show which platform drives sales.

</details>

## About the data

The retailer, Prism, and its staff are fictional; the data is a training dataset supplied by iO-Sphere. **No raw data and no `.pbix` file are in this repo**, only the yearly totals shown on the dashboard ([`data/`](data/)).
