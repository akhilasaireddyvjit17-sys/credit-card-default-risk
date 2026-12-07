# Credit Card Default Prediction & Portfolio Risk Analysis — HDFC Bank

**Intern:** Akhila · Internmo Advanced Data Analytics Internship · **Release:** v1.0

An end-to-end credit-risk project: 30,000 credit card customers are cleaned and engineered in Python, modelled in a normalised SQLite database, scored with a calibrated machine-learning probability-of-default (PD) model, and presented in an interactive Power BI risk dashboard with a high-risk watchlist.

> Prototype for decision support only. It must not be used to approve, decline or change credit for real customers.

## Results at a glance
| Measure | Result | PRD target |
|---|---|---|
| Test ROC-AUC (champion: calibrated XGBoost) | 0.783 | ≥ 0.75 (excellent ≥ 0.77) ✅ |
| KS statistic | 0.431 | ≥ 0.35 (excellent ≥ 0.40) ✅ |
| Recall at threshold 0.19 | 0.659 | ≥ 0.60 (excellent ≥ 0.65) ✅ |
| Precision at threshold 0.19 | 0.429 | ≥ 0.40 ✅ |
| CV vs test ROC-AUC gap | 0.005 | ≤ 0.03 ✅ |
| Dashboard KPIs vs Python | 0.00% difference | within ±0.5% ✅ |

## Key findings
1. **Repayment behaviour drives default.** Customers who pay on time default at 13–17%; one late month raises this to 34% and two or more to about 70%.
2. **Consecutive late months are the clearest warning sign:** 13.8% default with no delay vs 70.3% after six late months in a row.
3. **Low limits and high utilisation are riskier:** 31.8% default in the lowest credit-limit tier vs 14.0% in the highest; 32.0% above 80% utilisation.
4. **Demographics add little** (correlation with default between −0.03 and +0.03), so the model relies on behaviour; SEX is excluded from the model.
5. **Portfolio view:** total credit exposure NT\$1.54 billion; at the 70% watchlist threshold 1,498 customers (5%) are flagged with NT\$43.1 million potential capital at risk; at the cost-based 19% threshold 10,171 customers and NT\$151.2 million.

## Tool Path
- **Database:** SQLite (`data/credit_risk.db`, rebuilt by notebook 03)
- **BI tool:** Power BI Desktop (`dashboard/HDFC_Credit_Risk_Dashboard.pbix`)

## Data
- **Source:** UCI Machine Learning Repository — [Default of Credit Card Clients](https://archive.ics.uci.edu/dataset/350/default+of+credit+card+clients) (dataset ID 350)
- **Citation:** Yeh, I-C. & Lien, C-H. (2009). The comparisons of data mining techniques for the predictive accuracy of probability of default of credit card clients. *Expert Systems with Applications*, 36(2), 2473–2480.
- **Downloaded:** 4 December 2026 · **SHA-256 checksum:** `192309da4a21b4b81ad269002a3a15d3e15011c1ee0239680cb067adbd302cef` (also in `data/raw/checksum.txt`)
- 30,000 customers, Taiwan, April–September 2005; all amounts in New Taiwan Dollars (NT$). The raw `.xls` is not committed (see `.gitignore`); download it from the link above into `data/raw/`.

## Architecture
UCI raw file → **Python cleaning & features** (notebook 01, `src/features.py`) → **SQLite database** (notebook 03, `sql/`) → **ML model** (notebook 04, `src/evaluate.py`) → **Power BI dashboard** (notebook 05 prepares the data)

| Layer | Output |
|---|---|
| 1. Source | `data/raw/` + checksum |
| 2. Cleaning & features | `data/processed/credit_clean.csv`, `docs/data_dictionary.md` |
| 3. Storage & SQL | `data/credit_risk.db`, `sql/schema.sql`, `sql/q01–q08`, `data/exports/model_features.csv`, `docs/erd.png` |
| 4. Modelling | `models/pd_model.joblib`, `data/exports/risk_scores.csv`, `model_scores` table |
| 5. Presentation | `dashboard/` (.pbix, PDF, screenshots) |

## Repository structure
| Folder | Contents |
|---|---|
| `notebooks/` | 01_ingest_clean · 02_eda · 03_load_database · 04_modeling · 05_dashboard_prep |
| `src/` | `features.py` (cleaning rules C-01 to C-10) · `evaluate.py` (Gini, KS, lift, threshold) |
| `sql/` | `schema.sql` + 8 commented queries (CTEs, window SUM, NTILE, RANK, LAG) |
| `data/` | `processed/` clean data · `exports/` query results, model features, risk scores |
| `models/` | `pd_model.joblib` (calibrated XGBoost + threshold) |
| `dashboard/` | Power BI file, PDF export, theme, `screenshots/` |
| `docs/` | data dictionary, ERD, model evaluation, model card, assumptions log, presentation, `evidence/` |

## Setup and how to run
1. Install Python 3.10+ (Anaconda recommended), then: `pip install -r requirements.txt`
2. Download the UCI file and unzip `default of credit card clients.xls` into `data/raw/`
3. Run the notebooks in order (Kernel → Restart & Run All):
   1. `01_ingest_clean.ipynb` — validates and cleans, writes `credit_clean.csv`
   2. `02_eda.ipynb` — charts and insights
   3. `03_load_database.ipynb` — builds the SQLite database from `sql/schema.sql`, runs q01–q08, exports `model_features.csv`
   4. `04_modeling.ipynb` — trains, tunes, calibrates and explains the model; saves scores (tuning takes 10–20 minutes)
   5. `05_dashboard_prep.ipynb` — prepares `dashboard_customers.csv` and reconciles the KPIs
4. Open `dashboard/HDFC_Credit_Risk_Dashboard.pbix` in Power BI Desktop (or view the PDF export)

## Dashboard
| Page | Purpose |
|---|---|
| 1. Portfolio Overview | 4 KPI cards, PD threshold and LGD sliders, default rate by limit tier, age and education, exposure by risk band |
| 2. Risk Drivers & Model Performance | Default rate by repayment status and utilisation, PD distribution, SHAP drivers, model metrics |
| 3. High-Risk Watchlist | Customers above the PD threshold (default 70%), filters by limit tier and age group |
| 4. Customer Detail | Drill-through from the watchlist: one customer vs the portfolio, suggested action |

![Portfolio Overview](dashboard/screenshots/page1_portfolio_overview.png)
![Risk Drivers](dashboard/screenshots/page2_risk_drivers.png)
![High-Risk Watchlist](dashboard/screenshots/page3_watchlist.png)
![Customer Detail](dashboard/screenshots/page4_customer_detail.png)

## Documentation
- [Data dictionary and cleaning log](docs/data_dictionary.md)
- [Model evaluation report](docs/model_evaluation.md)
- [Model card](docs/model_card.md)
- [Assumptions log](docs/assumptions_log.md)
- [ERD](docs/erd.png)
- [Final presentation](docs/final_presentation.pdf)

## Evidence
| Week | Evidence |
|---|---|
| 1 | [Load check](docs/evidence/w1_load_check.png) · [Code fixes](docs/evidence/w1_code_fixes.png) · [Features](docs/evidence/w1_features.png) · [EDA](docs/evidence/w1_eda.png) |
| 2 | [Row counts](docs/evidence/w2_rowcounts.png) · [Tier default rates](docs/evidence/w2_tier_rates.png) · [Delinquency ranking](docs/evidence/w2_delinquency_rank.png) |
| 3 | [Model comparison](docs/evidence/w3_model_comparison.png) · [ROC + confusion matrix](docs/evidence/w3_roc_cm.png) · [Threshold](docs/evidence/w3_threshold.png) · [SHAP](docs/evidence/w3_shap.png) · [Fairness](docs/evidence/w3_fairness.png) · [Calibration](docs/evidence/w3_calibration.png) · [Decile lift](docs/evidence/w3_decile_lift.png) |
| 4 | [KPI reconciliation](docs/evidence/w4_kpi_reconciliation.png) · [Page 1](docs/evidence/w4_page1.png) · [Page 2](docs/evidence/w4_page2.png) · [Page 3](docs/evidence/w4_page3.png) · [Page 4](docs/evidence/w4_page4.png) · [Commit history](docs/evidence/w4_commits.png) |

## Limitations
- Data is from Taiwan in 2005; behaviour and economic conditions today are different
- Only six months of history; no income, employment or credit-bureau data
- The 5:1 cost ratio and LGD of 0.75 are planning assumptions, not bank figures
- Results are statistical associations, not causal effects
- Dashboard scores include training customers; all performance figures come from the unseen test set only

## Tools & References
- Python (pandas, numpy, matplotlib, scikit-learn, XGBoost, imbalanced-learn, SHAP), Jupyter Notebook, SQLite, Power BI Desktop, Git and GitHub Desktop
- Dataset: UCI Machine Learning Repository; Yeh & Lien (2009)
- AI assistant: Claude (Anthropic) was used for step-by-step guidance, explanations and debugging help, as allowed by the PRD; all work was run, checked and documented by the author