# Data Dictionary & Cleaning Log
Dataset: UCI Default of Credit Card Clients (Yeh & Lien, 2009) · 30,000 customers · Taiwan, April–September 2005
Currency: all amounts in New Taiwan Dollars (NT$)
Month order: 1 = September 2005 (most recent) … 6 = April 2005
Clean file: data/processed/credit_clean.csv (30,000 rows × 68 columns)

## Original columns
| Column | Description | Values |
|---|---|---|
| id | Customer ID | 1–30,000, unique |
| limit_bal | Credit limit (NT$) | 10,000 – 1,000,000 |
| sex | Gender — used only for the fairness check, never as a model feature | 1 = male, 2 = female |
| education | Education level (cleaned) | 1 = graduate school, 2 = university, 3 = high school, 4 = others |
| marriage | Marital status (cleaned) | 1 = married, 2 = single, 3 = others |
| age | Age in years | 21 – 79 |
| pay_1 … pay_6 | Repayment status (pay_1 was PAY_0 in the raw file) | −2 = no card use, −1 = paid in full, 0 = revolving credit (minimum paid, not late), 1–9 = months late |
| bill_amt1 … bill_amt6 | Bill statement amount (NT$); negative = credit balance | −339,603 – 1,664,089 |
| pay_amt1 … pay_amt6 | Amount paid (NT$) | 0 – 1,684,259 |
| default_next_month | Target: defaulted in October 2005 | 1 = yes, 0 = no (22.12% = 1) |

## Engineered columns
| Column | Formula / rule | Rule |
|---|---|---|
| pay_m_delay (m = 1–6) | max(pay_m, 0) — months overdue | C-04 |
| pay_m_no_use | 1 if pay_m = −2 | C-04 |
| pay_m_paid_full | 1 if pay_m = −1 | C-04 |
| util_m (m = 1–6) | bill_amt_m ÷ limit_bal, capped at 3.0 | C-07 |
| util_avg_6m / util_max_6m | Average / maximum of util_1 … util_6 | C-07 |
| util_trend | util_1 − util_6 (positive = usage rising) | C-07 |
| pay_ratio_m (m = 1–5) | pay_amt_m ÷ bill_amt_(m+1); = 1 if that bill ≤ 0; capped at 5.0 | C-08 |
| no_bill_m (m = 1–5) | 1 if bill_amt_(m+1) ≤ 0 | C-08 |
| pay_ratio_avg | Average of pay_ratio_1 … pay_ratio_5 | C-08 |
| months_delayed_6m | Number of months with a delay (0–6) | C-09 |
| max_delay_6m | Worst delay in the 6 months | C-09 |
| recent_delay | 1 if pay_1 > 0 (late in September) | C-09 |
| delay_streak | Consecutive late months ending in September (0–6) | C-09 |
| age_group | 21–25, 26–35, 36–45, 46–55, 56+ | C-10 |

## Cleaning log
| Rule | Issue found | Action |
|---|---|---|
| C-01 | Mixed-case names; PAY_0 breaks the 1–6 sequence | Lower-case names; PAY_0 → pay_1; target → default_next_month |
| C-02 | EDUCATION codes 0, 5, 6 not documented (14 + 280 + 51 = 345 rows) | Mapped to 4 (Others) → 468 in Others |
| C-03 | MARRIAGE code 0 not documented (54 rows) | Mapped to 3 (Others) → 377 in Others |
| C-04 | PAY codes −2 and 0 not documented | −2 = no use (small/zero bills); 0 = revolving credit (large bills, not late); raw codes kept + helper columns |
| C-05 | 0 duplicate IDs; 35 rows identical except ID | Kept — different customers with simple profiles |
| C-06 | Many IQR outliers in limits, bills, payments; 590–688 negative bills per month | No rows deleted; negative bills kept; capping only inside the Week 3 linear-model pipeline |
| C-07/C-08 | Division by zero or negative bills | Safe-division rules; result has 0 infinite and 0 missing values |

## Assumptions
- The payment recorded in a month pays the previous month's bill, so pay_amt_m is compared with bill_amt_(m+1).
- PAY code −2 is treated as "no card use" and 0 as "revolving credit, not late", based on bill amounts and default rates.