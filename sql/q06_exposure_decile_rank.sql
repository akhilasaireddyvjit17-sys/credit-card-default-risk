-- q06_exposure_decile_rank.sql
-- NTILE(10): exposure deciles by September bill (1 = highest exposure)
-- RANK(): within the top decile, rank accounts by 6-month delinquency severity
WITH exposure AS (
    SELECT b.customer_id, b.bill_amt AS sep_bill, c.limit_bal, c.default_next_month,
           NTILE(10) OVER (ORDER BY b.bill_amt DESC) AS exposure_decile
    FROM billing_history b
    JOIN customers c ON c.customer_id = b.customer_id
    WHERE b.month_index = 1
),
severity AS (
    SELECT customer_id, SUM(delay_months) AS severity_6m, MAX(delay_months) AS max_delay
    FROM repayment_status
    GROUP BY customer_id
),
ranked AS (
    SELECT e.customer_id, e.exposure_decile, e.sep_bill, e.limit_bal,
           s.severity_6m, s.max_delay, e.default_next_month,
           RANK() OVER (ORDER BY s.severity_6m DESC, e.sep_bill DESC) AS severity_rank
    FROM exposure e
    JOIN severity s ON s.customer_id = e.customer_id
    WHERE e.exposure_decile = 1
)
SELECT * FROM ranked
WHERE severity_rank <= 20
ORDER BY severity_rank;
