-- q07_utilisation_trend.sql
-- LAG(): compare each month's utilisation (bill / limit) with the previous month's
-- Months run oldest -> newest: month_index 6 (Apr) ... 1 (Sep), so ORDER BY month_index DESC
WITH util AS (
    SELECT b.customer_id, b.month_index,
           1.0 * b.bill_amt / c.limit_bal AS utilisation
    FROM billing_history b
    JOIN customers c ON c.customer_id = b.customer_id
),
lagged AS (
    SELECT customer_id, month_index, utilisation,
           LAG(utilisation) OVER (PARTITION BY customer_id ORDER BY month_index DESC) AS prev_utilisation
    FROM util
)
SELECT customer_id,
       ROUND(MAX(CASE WHEN month_index = 1 THEN utilisation END), 4)                    AS util_sep,
       ROUND(MAX(CASE WHEN month_index = 1 THEN utilisation - prev_utilisation END), 4) AS util_change_last_month,
       SUM(CASE WHEN utilisation > prev_utilisation THEN 1 ELSE 0 END)                  AS months_util_rising
FROM lagged
GROUP BY customer_id
ORDER BY customer_id;
