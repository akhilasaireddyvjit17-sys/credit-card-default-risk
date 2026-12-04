-- q04_rolling_delinquency_severity.sql
-- Window SUM: for each customer, moving total of months overdue
--   3-month window = current month + 2 previous months
--   6-month window = current month + 5 previous months
-- Months run oldest -> newest: month_index 6 (Apr) ... 1 (Sep), so ORDER BY month_index DESC
WITH rolling AS (
    SELECT customer_id, month_index, delay_months,
           SUM(delay_months) OVER (PARTITION BY customer_id ORDER BY month_index DESC
                                   ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS rolling_3m_severity,
           SUM(delay_months) OVER (PARTITION BY customer_id ORDER BY month_index DESC
                                   ROWS BETWEEN 5 PRECEDING AND CURRENT ROW) AS rolling_6m_severity
    FROM repayment_status
)
SELECT r.customer_id, r.rolling_3m_severity, r.rolling_6m_severity, c.default_next_month
FROM rolling r
JOIN customers c ON c.customer_id = r.customer_id
WHERE r.month_index = 1          -- keep the September (latest) value
ORDER BY r.rolling_6m_severity DESC, r.customer_id;
