"""Reusable model-evaluation functions used in notebooks/04_modeling.ipynb."""
import numpy as np
import pandas as pd
from sklearn.metrics import roc_auc_score, roc_curve, confusion_matrix


def gini(y_true, p):
    """Gini coefficient = 2 x ROC-AUC - 1."""
    return 2 * roc_auc_score(y_true, p) - 1


def ks_statistic(y_true, p):
    """Largest gap between the true-positive rate and the false-positive rate."""
    fpr, tpr, _ = roc_curve(y_true, p)
    return float((tpr - fpr).max())


def decile_lift_table(y_true, p):
    """Sort by PD, split into 10 equal groups (1 = riskiest) and compare with the average."""
    d = pd.DataFrame({"pd": np.asarray(p), "default": np.asarray(y_true)})
    d["decile"] = pd.qcut(d["pd"].rank(method="first", ascending=False), 10, labels=range(1, 11))
    t = d.groupby("decile", observed=True).agg(customers=("default", "size"),
                                               defaults=("default", "sum"))
    t["default_rate_pct"] = (100 * t["defaults"] / t["customers"]).round(1)
    t["lift"] = (t["default_rate_pct"] / (100 * d["default"].mean())).round(2)
    t["cum_capture_pct"] = (100 * t["defaults"].cumsum() / d["default"].sum()).round(1)
    return t


def threshold_table(y_true, p, cost_fn=5, cost_fp=1, thresholds=None):
    """Recall, precision, flag rate and expected cost for each threshold (FN = 5 x FP by default)."""
    if thresholds is None:
        thresholds = np.arange(0.05, 0.71, 0.01)
    rows = []
    for t in thresholds:
        tn, fp, fn, tp = confusion_matrix(y_true, (np.asarray(p) >= t).astype(int)).ravel()
        rows.append({"threshold": round(float(t), 2),
                     "recall": tp / (tp + fn),
                     "precision": tp / (tp + fp) if tp + fp else 0,
                     "flag_rate": (tp + fp) / len(y_true),
                     "cost_per_1000": 1000 * (cost_fn * fn + cost_fp * fp) / len(y_true)})
    return pd.DataFrame(rows)


def choose_threshold(table, min_recall=0.60, min_precision=0.40):
    """Lowest-cost threshold that meets the recall and precision rules."""
    ok = table[(table["recall"] >= min_recall) & (table["precision"] >= min_precision)]
    return ok.loc[ok["cost_per_1000"].idxmin()]