
  
    

        create or replace transient table PROJECT_DB.MODELED.fct_daily_stocks_ABRAHAMA
         as
        (-- ============================================================
-- fct_daily_stocks
-- Fact table: one row per stock symbol per trading day
-- Grain: SYMBOL + TRADE_DATE
-- Source: PROJECT_DB.MODELED.raw_stocks_ABRAHAMA
-- ============================================================
--
-- This is the central price fact table of your data warehouse.
-- It contains stock price data and derived price metrics only.
-- News data lives in its own warehouse models (dim_news, fct_daily_news)
-- and is joined to this table at the mart layer.
--
-- Marts must reference this table via ref() — never reach back
-- to staging directly.
--
-- COLUMNS TO BUILD:
--
--   Keys:
--     SYMBOL, TRADE_DATE
--
--   Price metrics (from raw_stocks):
--     OPEN, HIGH, LOW, CLOSE, VOLUME
--
--   Derived price metrics (calculate here so marts don't repeat logic):
--     DAILY_RANGE   — the spread between HIGH and LOW
--     DAILY_CHANGE  — the difference between CLOSE and OPEN
--     PCT_CHANGE    — DAILY_CHANGE as a percentage of OPEN (round to 4 decimals)
--                     Hint: guard against division by zero
--     DIRECTION     — 'UP', 'DOWN', or 'FLAT' based on CLOSE vs OPEN
--
-- HINT:
--   This model has no JOIN and no aggregation — one row in raw_stocks
--   produces one row here. Focus on getting the derived metrics right.
--   The DIRECTION CASE statement will be tested in Sprint 6.
--
-- ============================================================

-- TODO: Write your SELECT statement below
SELECT
    COALESCE(s.symbol_key, 0) AS symbol_key,
    COALESCE(d.date_key, 0) AS date_key,

    r.symbol,
    r.trade_date,
    r.open,
    r.high,
    r.low,
    r.close,
    r.volume,

    r.high - r.low AS daily_range,
    r.close - r.open AS daily_change,

    ROUND(
        ((r.close - r.open) / NULLIF(r.open, 0)) * 100,
        4
    ) AS pct_change,

    CASE
        WHEN r.close > r.open THEN 'UP'
        WHEN r.close < r.open THEN 'DOWN'
        ELSE 'FLAT'
    END AS direction

FROM PROJECT_DB.MODELED.raw_stocks_ABRAHAMA AS r

LEFT JOIN PROJECT_DB.MODELED.dim_symbols_ABRAHAMA AS s
    ON r.symbol = s.symbol

LEFT JOIN PROJECT_DB.MODELED.dim_date_ABRAHAMA AS d
    ON r.trade_date = d.full_date
        );
      
  