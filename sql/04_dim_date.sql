-- Calendar table -> dim_date.csv
-- month_num is used to sort month names Jan to Dec in the line chart.

SELECT
  date,
  year,
  quarter,
  month_num,
  month_name,
  week_start,
  day_name,
  is_weekend
FROM `prism-acquire.prism_star.dim_date`
ORDER BY date;
