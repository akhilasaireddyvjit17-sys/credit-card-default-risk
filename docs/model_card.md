# Model Card – Credit Card PD Model v1.0

## 1. Purpose and intended use
Early-warning probability-of-default (PD) scores for each credit card customer for next month, to support the risk team in prioritising early-warning outreach and limit reviews. Decision-support prototype only.

## 2. Not intended for
Automated credit approval, credit-limit changes, collections decisions or any decision about real customers. Outputs must always be reviewed by a person.

## 3. Data
- Source: UCI Machine Learning Repository – Default of Credit Card Clients (Yeh & Lien, 2009)
- 30,000 customers, Taiwan, April–September 2005; all amounts in New Taiwan Dollars (NT$)
- Target: default_next_month (22.12% = 1)
- Split: stratified 80/20 – 24,000 train / 6,000 test (random seed 42)

## 4. Features
- 35 model features: limit_bal, age, education, marriage, pay_1–pay_6, bill_amt1–6, pay_amt1–6, util_avg_6m, util_max_6m, util_trend (C-07), pay_ratio_avg (C-08), months_delayed_6m, max_delay_6m, recent_delay, delay_streak (C-09), severity_3m, severity_6m, months_util_rising (SQL, q04/q07)
- SEX is excluded from the model and used only for the fairness check (C-10)
- Education and marriage are one-hot encoded; full definitions in docs/data_dictionary.md

## 5. Model
- Algorithm: XGBoost classifier (champion), compared with Logistic Regression and Random Forest under the same stratified 5-fold cross-validation
- Tuning: RandomizedSearchCV (20 combinations × 5 folds)
- Key hyperparameters: n_estimators 300, max_depth 4, learning_rate 0.02, min_child_weight 20, subsample 0.7, colsample_bytree 0.9
- Imbalance: class weights (scale_pos_weight ≈ 3.5); class weights beat SMOTE in cross-validation
- Calibration: isotonic calibration (5-fold, training data only)
- Leakage controls: split before any fitting; all preprocessing inside the pipeline

## 6. Performance (held-out test set, 6,000 customers)
| Metric | Value | PRD target |
|---|---|---|
| ROC-AUC | 0.783 | ≥ 0.75 (excellent ≥ 0.77) ✅ |
| Gini | 0.567 | – |
| KS | 0.431 | ≥ 0.35 (excellent ≥ 0.40) ✅ |
| Recall @ 0.19 | 0.659 | ≥ 0.60 (excellent ≥ 0.65) ✅ |
| Precision @ 0.19 | 0.429 | ≥ 0.40 ✅ |
| F1 @ 0.19 | 0.520 | – |
| Brier score | 0.134 (0.180 before calibration) | – |
| CV vs test ROC-AUC gap | 0.788 vs 0.783 = 0.005 | ≤ 0.03 (excellent ≤ 0.02) ✅ |
| Decile lift | Top 10%: default rate 70.2%, lift 3.17, captures 31.7% of defaulters; top 30% captures 63.1% | – |

## 7. Threshold and cost basis
- Cost assumption: a missed default (false negative) costs 5 × a false alarm (false positive)
- Threshold chosen on out-of-fold training predictions: lowest expected cost with recall ≥ 0.60 and precision ≥ 0.40 → 0.19
- Confusion matrix at 0.19 (test): TP 875 · FN 452 · FP 1,165 · TN 3,508; 34% of customers flagged
- The dashboard watchlist uses the PRD default of 70% (Very High band) and is adjustable with a slider

## 8. Explainability (SHAP, top 5 drivers)
| Feature | Direction of effect |
|---|---|
| severity_3m (months overdue, last 3 months) | Higher → higher risk |
| pay_1 (September repayment status) | Later payment → higher risk |
| months_delayed_6m | More late months → higher risk |
| max_delay_6m | Longer worst delay → higher risk |
| util_max_6m (peak credit utilisation) | Higher utilisation → higher risk |
Local examples: customer 1957 (PD 0.99, defaulted) – all top drivers raise risk; customer 28654 (PD 0.01, did not default) – all top drivers lower risk.

## 9. Fairness (test set, threshold 0.19)
| Group | Recall | Precision | Flag rate |
|---|---|---|---|
| Female | 0.657 | 0.426 | 32.9% |
| Male | 0.663 | 0.434 | 35.7% |
| Age 21–25 | 0.75 | 0.42 | 45% |
| Age 26–35 | 0.63 | 0.42 | 30% |
| Age 36–45 | 0.63 | 0.44 | 32% |
| Age 46–55 | 0.69 | 0.45 | 38% |
| Age 56+ | 0.72 | 0.45 | 41% |
Observations: no material gap between women and men. Higher flag rates for the youngest and oldest groups follow their higher actual default rates (25.6% and 25.8%). The 56+ group is small (178 test customers), so its figures are less certain. Fairness should be monitored if the model is used.

## 10. Limitations and risks
- Data is from Taiwan in 2005; customer behaviour and economic conditions today are different
- Only 6 months of history; no income, employment or bureau data
- Cost ratio (5:1) and LGD (0.75) are planning assumptions, not bank figures
- Scores for training customers are shown on the dashboard; all performance figures come from the unseen test set only
- Statistical associations, not causal effects

## 11. Version and owner
- model_version: xgb_calibrated_v1.0
- Date: December 2026
- Author: Akhila (Internmo Advanced Data Analytics Internship)
- Files: models/pd_model.joblib, data/exports/risk_scores.csv, model_scores table
- Repository tag: v1.0