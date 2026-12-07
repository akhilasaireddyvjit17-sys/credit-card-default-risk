"""Reusable data-cleaning and feature-engineering functions (rules C-01 to C-10).
Same logic as notebooks/01_ingest_clean.ipynb; see docs/data_dictionary.md."""
import numpy as np
import pandas as pd

MONTHS = range(1, 7)   # 1 = September 2005 (latest) ... 6 = April 2005


def standardise_columns(df):
    """C-01: rename PAY_0 -> PAY_1 and the target column, make all names lower-case."""
    df = df.rename(columns={"PAY_0": "PAY_1", "default payment next month": "default_next_month"})
    df.columns = df.columns.str.lower()
    return df


def regroup_codes(df):
    """C-02 / C-03: map undocumented EDUCATION (0, 5, 6) and MARRIAGE (0) codes to 'Others'."""
    df = df.copy()
    df["education"] = df["education"].replace({0: 4, 5: 4, 6: 4})
    df["marriage"] = df["marriage"].replace({0: 3})
    return df


def add_pay_flags(df):
    """C-04: months overdue, no-use flag (-2) and paid-in-full flag (-1) for each month."""
    df = df.copy()
    for m in MONTHS:
        df[f"pay_{m}_delay"] = df[f"pay_{m}"].clip(lower=0)
        df[f"pay_{m}_no_use"] = (df[f"pay_{m}"] == -2).astype(int)
        df[f"pay_{m}_paid_full"] = (df[f"pay_{m}"] == -1).astype(int)
    return df


def add_utilisation(df, cap=3.0):
    """C-07: bill / credit limit per month (capped), plus 6-month average, maximum and trend."""
    df = df.copy()
    for m in MONTHS:
        df[f"util_{m}"] = (df[f"bill_amt{m}"] / df["limit_bal"]).clip(upper=cap)
    cols = [f"util_{m}" for m in MONTHS]
    df["util_avg_6m"] = df[cols].mean(axis=1)
    df["util_max_6m"] = df[cols].max(axis=1)
    df["util_trend"] = df["util_1"] - df["util_6"]
    return df


def add_payment_ratio(df, cap=5.0):
    """C-08: payment in month m / bill of month m+1 (safe division: ratio = 1 if bill <= 0)."""
    df = df.copy()
    for m in range(1, 6):
        prev_bill = df[f"bill_amt{m+1}"]
        df[f"no_bill_{m}"] = (prev_bill <= 0).astype(int)
        ratio = np.where(prev_bill > 0, df[f"pay_amt{m}"] / prev_bill.where(prev_bill > 0, 1), 1.0)
        df[f"pay_ratio_{m}"] = pd.Series(ratio, index=df.index).clip(upper=cap)
    df["pay_ratio_avg"] = df[[f"pay_ratio_{m}" for m in range(1, 6)]].mean(axis=1)
    return df


def add_delinquency(df):
    """C-09: number of late months, worst delay, late in September, consecutive-delay streak."""
    df = df.copy()
    delay_cols = [f"pay_{m}_delay" for m in MONTHS]
    df["months_delayed_6m"] = (df[delay_cols] > 0).sum(axis=1)
    df["max_delay_6m"] = df[delay_cols].max(axis=1)
    df["recent_delay"] = (df["pay_1"] > 0).astype(int)
    streak = np.zeros(len(df), dtype=int)
    still_late = np.ones(len(df), dtype=bool)
    for m in MONTHS:
        still_late &= (df[f"pay_{m}"] > 0).values
        streak += still_late
    df["delay_streak"] = streak
    return df


def add_age_group(df):
    """C-10: age bands. SEX is kept only for the fairness check, never as a model feature."""
    df = df.copy()
    df["age_group"] = pd.cut(df["age"], bins=[20, 25, 35, 45, 55, 120],
                             labels=["21-25", "26-35", "36-45", "46-55", "56+"])
    return df


def build_features(raw):
    """Run all cleaning and feature rules on the raw UCI file (read with header=1)."""
    df = standardise_columns(raw)
    df = regroup_codes(df)
    df = add_pay_flags(df)
    df = add_utilisation(df)
    df = add_payment_ratio(df)
    df = add_delinquency(df)
    df = add_age_group(df)
    return df