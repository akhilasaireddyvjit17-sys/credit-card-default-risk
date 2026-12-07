# Model Evaluation Report — Credit Card Default PD Model

**Model:** XGBoost (tuned) with isotonic calibration · **Version:** xgb_calibrated_v1.0 · **Notebook:** notebooks/04_modeling.ipynb
**Data:** 30,000 customers (UCI Default of Credit Card Clients), stratified 80/20 split (24,000 train / 6,000 test), random seed 42. SEX excluded from features.

## 1. Model comparison (5-fold cross-validation on training data)
| Model | CV ROC-AUC | Recall @0.5 | Precision @0.5 |
|---|---|---|---|
| XGBoost (tuned) | 0.788 | 0.644 | 0.473 |
| Random Forest (tuned) | 0.787 | 0.620 | 0.487 |
| Random Forest (class weights) | 0.787 | 0.604 | 0.498 |
| XGBoost (class weights) | 0.786 | 0.638 | 0.472 |
| XGBoost (SMOTE) | 0.785 | 0.394 | 0.657 |
| Logistic Regression (class weights) | 0.773 | 0.620 | 0.469 |
| Logistic Regression (SMOTE) | 0.772 | 0.617 | 0.469 |

Class weights outperformed SMOTE (SMOTE + XGBoost recall only 0.39), so class weights were used.

## 2. Test-set results (6,000 unseen customers)
| Model | ROC-AUC | Gini | KS |
|---|---|---|---|
| **XGBoost (tuned, calibrated) — champion** | **0.783** | **0.567** | **0.431** |
| Random Forest (tuned) | 0.779 | 0.558 | 0.430 |
| Logistic Regression | 0.762 | 0.524 | 0.400 |

**Why XGBoost won:** best ROC-AUC, KS and recall on the test set; test AUC only 0.005 below CV AUC (no overfitting).

## 3. Calibration
Class weights inflated PDs (mean 0.424 vs actual 0.221). Isotonic calibration: Brier 0.180 → 0.134, mean PD 0.222, ROC-AUC unchanged.

## 4. Threshold selection
Cost assumption: missed default (FN) = 5 × false alarm (FP). Threshold chosen on out-of-fold training predictions to minimise expected cost with recall ≥ 0.60 and precision ≥ 0.40 → **0.19**.

| Test set @0.19 | Value | Target |
|---|---|---|
| Recall | 0.659 | ≥ 0.60 ✅ |
| Precision | 0.429 | ≥ 0.40 ✅ |
| F1 | 0.520 | – |
| Flag rate | 34.0% | – |
| Confusion matrix | TP 875 · FN 452 · FP 1,165 · TN 3,508 | – |

## 5. Decile lift (test set)
Top 10%: default rate 70.2%, lift 3.17, captures 31.7% of defaulters. Top 30% captures 63.1%. Bottom 10%: default rate 4.5%.

## 6. Explainability (SHAP)
Top drivers: severity_3m, pay_1, months_delayed_6m, max_delay_6m, util_max_6m, severity_6m, limit_bal. Local examples: customer 1957 (PD 0.99, defaulted) — all drivers raise risk; customer 28654 (PD 0.01, no default) — all drivers lower risk.

## 7. Fairness (test set @0.19)
| Group | Recall | Precision | Flag rate |
|---|---|---|---|
| Female | 0.657 | 0.426 | 32.9% |
| Male | 0.663 | 0.434 | 35.7% |
| Age 21–25 / 26–35 / 36–45 / 46–55 / 56+ | 0.75 / 0.63 / 0.63 / 0.69 / 0.72 | 0.42 / 0.42 / 0.44 / 0.45 / 0.45 | 45% / 30% / 32% / 38% / 41% |

No material gap; differences in flag rate follow actual default rates.

## 8. Portfolio scoring
Risk bands follow the PRD (Very High > 70%); High starts at the cost-based threshold of 0.19.

| Risk band | PD range | Customers | Suggested action |
|---|---|---|---|
| Low | < 0.10 | 9,046 | Business as usual |
| Medium | 0.10–0.19 | 10,783 | Monitor monthly |
| High | 0.19–0.70 | 8,673 | Early-warning outreach and limit review |
| Very High | ≥ 0.70 | 1,498 | Immediate review; watchlist |

- At the cost-based threshold (0.19): 10,171 customers flagged (High + Very High), potential capital at risk NT\$151.2 million (LGD 0.75)
- At the dashboard watchlist threshold (0.70): 1,498 customers, exposure NT\$76.3 million, potential capital at risk NT\$43.1 million
- Calibration check: average predicted PD 22.1% = actual default rate 22.1%

## 9. Limitations
Data from Taiwan, 2005; prototype for decision support only — not for real credit decisions. Cost ratio (5:1) and LGD (0.75) are planning assumptions.