-- Monthly revenue, ad spend and blended ROAS -> blended_roas_by_month.csv
-- Sales and ad spend are each summed by month first, then joined.
-- Joining the raw tables would repeat every sales row once per ad-spend row.

SELECT
  s.month,
  ROUND(s.revenue, 2)                        AS revenue,
  ROUND(a.ad_spend, 2)                       AS ad_spend,
  ROUND(SAFE_DIVIDE(s.revenue, a.ad_spend), 2) AS blended_roas
FROM (
  SELECT
    DATE_TRUNC(date, MONTH) AS month,
    SUM(line_revenue)       AS revenue       -- item lines only: no shipping, no return adjustments
  FROM `prism-acquire.prism_star.fact_sales`
  GROUP BY month
) AS s
JOIN (
  SELECT
    DATE_TRUNC(date, MONTH) AS month,
    SUM(cost)               AS ad_spend      -- Google + Meta + RTB House together
  FROM `prism-acquire.prism_star.fact_ad_spend_daily`
  GROUP BY month
) AS a
  ON s.month = a.month
ORDER BY s.month;
