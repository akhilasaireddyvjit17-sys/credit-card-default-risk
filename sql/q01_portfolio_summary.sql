-- q01_portfolio_summary.sql
-- Overall size, default rate and credit exposure of the portfolio (amounts in NT$)
SELECT
    COUNT(*)                                        AS customers,
    SUM(default_next_month)                         AS defaults,
    ROUND(100.0 * AVG(default_next_month), 2)       AS default_rate_pct,
    ROUND(SUM(limit_bal))                           AS total_credit_limit,
    ROUND(AVG(limit_bal))                           AS avg_credit_limit,
    (SELECT ROUND(SUM(bill_amt)) FROM billing_history
      WHERE month_index = 1)                        AS total_sep_bill_exposure
FROM customers;
