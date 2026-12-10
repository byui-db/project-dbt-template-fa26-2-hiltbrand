
  
    

        create or replace transient table PROJECT_DB.MODELED.dim_symbols_ABRAHAMA
         as
        (-- ============================================================
-- dim_symbols
-- Dimension table: one row per unique stock symbol
-- Grain: SYMBOL
-- Source: PROJECT_DB.MODELED.raw_stocks_ABRAHAMA
-- ============================================================
--
-- Contains descriptive attributes about each ticker derived from
-- the full trading history in your dataset. Marts join against
-- this table to enrich stock performance data with symbol-level
-- context such as all-time highs and historical averages.
--
-- In a production DW you would enrich this with a reference API
-- (e.g., company name, sector, market cap). For this project
-- derive what you can from the data you have.
--
-- COLUMNS TO BUILD:
--
--   Key:
--     SYMBOL
--
--   Date range this symbol appears in your dataset:
--     FIRST_SEEN_DATE     — earliest TRADE_DATE for this symbol
--     LAST_SEEN_DATE      — latest TRADE_DATE for this symbol
--     TOTAL_TRADING_DAYS  — count of trading days in your dataset
--
--   Price statistics across the full history:
--     ALL_TIME_HIGH    — highest HIGH value ever recorded
--     ALL_TIME_LOW     — lowest LOW value ever recorded
--     AVG_CLOSE_PRICE  — average closing price across all days
--
--   Volume:
--     AVG_DAILY_VOLUME  — average trading volume (useful for filtering
--                         inactive tickers)
--
-- HINT:
--   This table has one row per SYMBOL. Think about what that means
--   for your GROUP BY and which functions collapse multiple trading
--   days into a single descriptive row.
--
-- HINT:
--   ALL_TIME_HIGH is used downstream in the DA mart to calculate
--   how far each day's close is from the peak. Make sure your
--   aggregation captures the true maximum across all history.
--
-- ============================================================

-- TODO: Write your SELECT statement below
WITH symbol_stats AS (
    SELECT
        symbol,
        MIN(trade_date) AS first_seen_date,
        MAX(trade_date) AS last_seen_date,
        COUNT(*) AS total_trading_days,
        MAX(high) AS all_time_high,
        MIN(low) AS all_time_low,
        AVG(close) AS avg_close_price,
        AVG(volume) AS avg_daily_volume

    FROM PROJECT_DB.MODELED.raw_stocks_ABRAHAMA
    GROUP BY symbol
),

numbered_symbols AS (
    SELECT
        ROW_NUMBER() OVER (ORDER BY symbol) AS symbol_key,
        symbol,
        first_seen_date,
        last_seen_date,
        total_trading_days,
        all_time_high,
        all_time_low,
        avg_close_price,
        avg_daily_volume

    FROM symbol_stats
)

SELECT
    0                  AS symbol_key,
    'Unknown'          AS symbol,
    '1900-01-01'::DATE AS first_seen_date,
    '1900-01-01'::DATE AS last_seen_date,
    0                  AS total_trading_days,
    0                  AS all_time_high,
    0                  AS all_time_low,
    0                  AS avg_close_price,
    0                  AS avg_daily_volume

UNION ALL

SELECT
    symbol_key,
    symbol,
    first_seen_date,
    last_seen_date,
    total_trading_days,
    all_time_high,
    all_time_low,
    avg_close_price,
    avg_daily_volume

FROM numbered_symbols
        );
      
  