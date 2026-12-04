-- schema.sql — Credit card default risk database (SQLite)
-- Creates the normalized tables. Run again to rebuild from scratch.

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS model_scores;
DROP TABLE IF EXISTS customer_features;
DROP TABLE IF EXISTS repayment_status;
DROP TABLE IF EXISTS billing_history;
DROP TABLE IF EXISTS customers;

-- One row per customer
CREATE TABLE customers (
    customer_id        INTEGER PRIMARY KEY,
    limit_bal          REAL    NOT NULL CHECK (limit_bal > 0),
    sex                INTEGER CHECK (sex IN (1, 2)),
    education          INTEGER CHECK (education BETWEEN 1 AND 4),
    marriage           INTEGER CHECK (marriage BETWEEN 1 AND 3),
    age                INTEGER CHECK (age BETWEEN 18 AND 100),
    age_group          TEXT,
    default_next_month INTEGER NOT NULL CHECK (default_next_month IN (0, 1))
);

-- One row per customer per month (1 = Sep 2005 ... 6 = Apr 2005)
CREATE TABLE billing_history (
    customer_id     INTEGER NOT NULL REFERENCES customers(customer_id),
    month_index     INTEGER NOT NULL CHECK (month_index BETWEEN 1 AND 6),
    statement_month TEXT    NOT NULL,
    bill_amt        REAL,
    pay_amt         REAL    CHECK (pay_amt >= 0),
    PRIMARY KEY (customer_id, month_index)
);

-- One row per customer per month
CREATE TABLE repayment_status (
    customer_id  INTEGER NOT NULL REFERENCES customers(customer_id),
    month_index  INTEGER NOT NULL CHECK (month_index BETWEEN 1 AND 6),
    pay_status   INTEGER NOT NULL CHECK (pay_status BETWEEN -2 AND 9),
    delay_months INTEGER NOT NULL CHECK (delay_months >= 0),
    PRIMARY KEY (customer_id, month_index)
);

-- Engineered features from Notebook 01 (one row per customer)
CREATE TABLE customer_features (
    customer_id       INTEGER PRIMARY KEY REFERENCES customers(customer_id),
    util_avg_6m       REAL,
    util_max_6m       REAL,
    util_trend        REAL,
    pay_ratio_avg     REAL,
    months_delayed_6m INTEGER,
    max_delay_6m      INTEGER,
    recent_delay      INTEGER,
    delay_streak      INTEGER
);

-- Probability-of-default scores (filled in Week 3)
CREATE TABLE model_scores (
    customer_id   INTEGER PRIMARY KEY REFERENCES customers(customer_id),
    pd_score      REAL CHECK (pd_score BETWEEN 0 AND 1),
    risk_band     TEXT,
    flagged       INTEGER CHECK (flagged IN (0, 1)),
    model_version TEXT,
    scored_at     TEXT
);

CREATE INDEX idx_billing_month   ON billing_history(month_index);
CREATE INDEX idx_repayment_month ON repayment_status(month_index);