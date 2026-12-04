-- q05_delay_streak.sql
-- Window SUM as a running counter: starting from September (month_index 1) and going back,
-- count how many on-time months have been seen so far. While that count is still 0,
-- the customer has been late every month -> those months form the current streak.
WITH marked AS (
    SELECT customer_id, month_index, delay_months,
           SUM(CASE WHEN delay_months = 0 THEN 1 ELSE 0 END)
               OVER (PARTITION BY customer_id ORDER BY month_index
                     ROWS UNBOUNDED PRECEDING) AS on_time_so_far
    FROM repayment_status
)
SELECT customer_id,
       SUM(CASE WHEN on_time_so_far = 0 THEN 1 ELSE 0 END) AS sql_delay_streak
FROM marked
GROUP BY customer_id
ORDER BY customer_id;
