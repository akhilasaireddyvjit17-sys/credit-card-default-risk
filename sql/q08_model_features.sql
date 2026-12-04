-- q08_model_features.sql
-- q08 staging: pivot the long monthly tables back to one row per customer
DROP TABLE IF EXISTS stg_pay;
CREATE TEMP TABLE stg_pay AS
SELECT customer_id,
       MAX(CASE WHEN month_index = 1 THEN pay_status END) AS pay_1,
       MAX(CASE WHEN month_index = 2 THEN pay_status END) AS pay_2,
       MAX(CASE WHEN month_index = 3 THEN pay_status END) AS pay_3,
       MAX(CASE WHEN month_index = 4 THEN pay_status END) AS pay_4,
       MAX(CASE WHEN month_index = 5 THEN pay_status END) AS pay_5,
       MAX(CASE WHEN month_index = 6 THEN pay_status END) AS pay_6,
       SUM(CASE WHEN month_index <= 3 THEN delay_months ELSE 0 END) AS severity_3m,
       SUM(delay_months) AS severity_6m
FROM repayment_status GROUP BY customer_id;
CREATE UNIQUE INDEX idx_stg_pay ON stg_pay(customer_id);

DROP TABLE IF EXISTS stg_bill;
CREATE TEMP TABLE stg_bill AS
SELECT customer_id,
       MAX(CASE WHEN month_index = 1 THEN bill_amt END) AS bill_amt1,
       MAX(CASE WHEN month_index = 2 THEN bill_amt END) AS bill_amt2,
       MAX(CASE WHEN month_index = 3 THEN bill_amt END) AS bill_amt3,
       MAX(CASE WHEN month_index = 4 THEN bill_amt END) AS bill_amt4,
       MAX(CASE WHEN month_index = 5 THEN bill_amt END) AS bill_amt5,
       MAX(CASE WHEN month_index = 6 THEN bill_amt END) AS bill_amt6,
       MAX(CASE WHEN month_index = 1 THEN pay_amt END)  AS pay_amt1,
       MAX(CASE WHEN month_index = 2 THEN pay_amt END)  AS pay_amt2,
       MAX(CASE WHEN month_index = 3 THEN pay_amt END)  AS pay_amt3,
       MAX(CASE WHEN month_index = 4 THEN pay_amt END)  AS pay_amt4,
       MAX(CASE WHEN month_index = 5 THEN pay_amt END)  AS pay_amt5,
       MAX(CASE WHEN month_index = 6 THEN pay_amt END)  AS pay_amt6
FROM billing_history GROUP BY customer_id;
CREATE UNIQUE INDEX idx_stg_bill ON stg_bill(customer_id);

DROP TABLE IF EXISTS stg_util;
CREATE TEMP TABLE stg_util AS
SELECT customer_id, SUM(CASE WHEN util > prev_util THEN 1 ELSE 0 END) AS months_util_rising
FROM (SELECT b.customer_id, 1.0 * b.bill_amt / c.limit_bal AS util,
             LAG(1.0 * b.bill_amt / c.limit_bal)
                 OVER (PARTITION BY b.customer_id ORDER BY b.month_index DESC) AS prev_util
      FROM billing_history b JOIN customers c ON c.customer_id = b.customer_id)
GROUP BY customer_id;
CREATE UNIQUE INDEX idx_stg_util ON stg_util(customer_id);

-- q08 final: CTE joining customers, staging tables and engineered features
WITH model_features AS (
    SELECT c.customer_id, c.limit_bal, c.sex, c.education, c.marriage, c.age, c.age_group,
           p.pay_1, p.pay_2, p.pay_3, p.pay_4, p.pay_5, p.pay_6,
           b.bill_amt1, b.bill_amt2, b.bill_amt3, b.bill_amt4, b.bill_amt5, b.bill_amt6,
           b.pay_amt1, b.pay_amt2, b.pay_amt3, b.pay_amt4, b.pay_amt5, b.pay_amt6,
           f.util_avg_6m, f.util_max_6m, f.util_trend, f.pay_ratio_avg,
           f.months_delayed_6m, f.max_delay_6m, f.recent_delay, f.delay_streak,
           p.severity_3m, p.severity_6m, u.months_util_rising,
           c.default_next_month
    FROM customers c
    JOIN stg_pay           p ON p.customer_id = c.customer_id
    JOIN stg_bill          b ON b.customer_id = c.customer_id
    JOIN stg_util          u ON u.customer_id = c.customer_id
    JOIN customer_features f ON f.customer_id = c.customer_id
)
SELECT * FROM model_features ORDER BY customer_id;
