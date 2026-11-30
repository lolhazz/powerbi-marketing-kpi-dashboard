-- Clicks, impressions and CTR by platform and year -> ctr_by_platform_2022_2023.csv
-- Totals are kept so CTR can be recalculated in Power BI as SUM(clicks) / SUM(impressions),
-- instead of averaging percentages, which would weight a quiet day the same as a busy one.
-- Note: Meta data starts in July 2022.

SELECT
  platform,
  EXTRACT(YEAR FROM date)                         AS year,
  SUM(clicks)                                     AS total_clicks,
  SUM(impressions)                                AS total_impressions,
  ROUND(SAFE_DIVIDE(SUM(clicks), SUM(impressions)), 4) AS ctr
FROM `prism-acquire.prism_star.fact_ad_spend_daily`
WHERE EXTRACT(YEAR FROM date) IN (2022, 2023)
GROUP BY platform, year
ORDER BY year, ctr DESC;
