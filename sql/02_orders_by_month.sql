-- Distinct orders per month -> orders_by_month.csv
-- fact_sales has one row per item line, so an order with 3 items has 3 rows.
-- COUNT(DISTINCT transaction_id) counts each order once. Guest orders are included.

SELECT
  DATE_TRUNC(date, MONTH)        AS month,
  COUNT(DISTINCT transaction_id) AS orders
FROM `prism-acquire.prism_star.fact_sales`
GROUP BY month
ORDER BY month;
