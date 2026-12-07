# Assumptions Log

| # | Area | Assumption | Reason |
|---|---|---|---|
| 1 | Data | PAY code −2 = no card use; 0 = revolving credit, not late | Bill amounts and default rates per code (Notebook 01, Step 4) |
| 2 | Data | EDUCATION 0/5/6 → 4 (Others); MARRIAGE 0 → 3 (Others) | Undocumented codes, small groups |
| 3 | Data | Payment in month m pays the bill of month m+1 | PRD guidance; used for pay_ratio |
| 4 | Data | Outliers and negative bills kept; capping only inside the Logistic Regression pipeline | Real customers / credit balances |
| 5 | Database | SQLite chosen; credit-limit tiers at LIMIT_BAL quartiles (50k / 140k / 240k) | Simplicity; quartiles checked in Notebook 03 |
| 6 | Model | SEX excluded from features, used only for fairness | Responsible lending |
| 7 | Model | Class weights used instead of SMOTE | Better recall in cross-validation |
| 8 | Model | Missed default costs 5 × a false alarm | PRD planning assumption |
| 9 | Model | Threshold 0.19 = lowest cost with recall ≥ 0.60 and precision ≥ 0.40 | Notebook 04, Step 10 |
| 10 | Model | Risk bands: Low < 0.10, Medium 0.10–0.19, High 0.19–0.70, Very High ≥ 0.70 | PRD risk-band table; High starts at the cost-based threshold, Very High = watchlist |
| 11 | Dashboard | Watchlist default threshold 70% (adjustable 5–95%); EAD = max(September bill, 0); LGD = 0.75 (adjustable 0.45–1.00) | PRD KPI definitions |
| 12 | Dashboard | Capital at risk = PD × EAD × LGD for flagged accounts | PRD expected-loss formula |
| 13 | Scope | Outputs are a prototype and must not be used for real credit decisions | PRD analytical boundary |