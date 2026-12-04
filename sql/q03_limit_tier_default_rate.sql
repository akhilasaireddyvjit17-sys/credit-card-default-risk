-- q03_limit_tier_default_rate.sql
-- CTE: assign each customer to a credit-limit tier (cut-offs = LIMIT_BAL quartiles),
-- then count customers, defaults and default rate per tier
WITH tiered AS (
    SELECT customer_id, limit_bal, default_next_month,
           CASE WHEN limit_bal <=  50000 THEN '1-Low'
                WHEN limit_bal <= 140000 THEN '2-Medium'
                WHEN limit_bal <= 240000 THEN '3-High'
                ELSE '4-Premium' END AS limit_tier
    FROM customers
)
SELECT limit_tier,
       COUNT(*)                                  AS customers,
       SUM(default_next_month)                   AS defaults,
       ROUND(100.0 * AVG(default_next_month), 2) AS default_rate_pct,
       MIN(limit_bal)                            AS min_limit,
       MAX(limit_bal)                            AS max_limit
FROM tiered
GROUP BY limit_tier
ORDER BY limit_tier;
