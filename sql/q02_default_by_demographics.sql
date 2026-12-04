-- q02_default_by_demographics.sql
-- Default rate for each education level, marital status and age group
SELECT 'education' AS dimension,
       CASE education WHEN 1 THEN 'Graduate school' WHEN 2 THEN 'University'
                      WHEN 3 THEN 'High school' ELSE 'Others' END AS segment,
       COUNT(*) AS customers,
       SUM(default_next_month) AS defaults,
       ROUND(100.0 * AVG(default_next_month), 2) AS default_rate_pct
FROM customers GROUP BY education
UNION ALL
SELECT 'marriage',
       CASE marriage WHEN 1 THEN 'Married' WHEN 2 THEN 'Single' ELSE 'Others' END,
       COUNT(*), SUM(default_next_month), ROUND(100.0 * AVG(default_next_month), 2)
FROM customers GROUP BY marriage
UNION ALL
SELECT 'age_group', age_group,
       COUNT(*), SUM(default_next_month), ROUND(100.0 * AVG(default_next_month), 2)
FROM customers GROUP BY age_group
ORDER BY dimension, segment;
