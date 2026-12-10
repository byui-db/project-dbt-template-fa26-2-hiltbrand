
  
    

        create or replace transient table PROJECT_DB.MODELED.dim_date_ABRAHAMA
         as
        (-- ============================================================
-- dim_date
-- Dimension table: one row per calendar date
-- Grain: DATE_KEY
-- Source: generated — no source table needed
-- ============================================================
--
-- The date dimension is the backbone of your data warehouse.
-- Every fact table (fct_daily_stocks, fct_daily_weather) and
-- every dimension with a date attribute (dim_news) joins through
-- this table. It is what connects all your models together.
--
-- Unlike every other model in this project, dim_date is not built
-- from a source table — it is generated using Snowflake's GENERATOR
-- function which produces a sequence of rows you convert to dates.
--
-- WORKING EXAMPLE — adapt the date range to fit your dataset:
-- TODO: Change the start date and ROWCOUNT to match your data range
--       Check the earliest and latest dates in your RAW tables first

WITH date_spine AS (
    SELECT
        DATEADD(DAY, SEQ4(), '2026-09-15'::DATE) AS full_date
    FROM TABLE(GENERATOR(ROWCOUNT => 365 * 5))
),

calendar_dates AS (
    SELECT
        TO_NUMBER(TO_CHAR(full_date, 'YYYYMMDD')) AS date_key,
        full_date,

        DAYNAME(full_date)                        AS day_of_week_name,
        DAYOFWEEKISO(full_date)                   AS day_of_week_num,
        DAY(full_date)                            AS day_of_month,

        WEEKOFYEAR(full_date)                     AS week_of_year,
        MONTH(full_date)                          AS month_num,
        MONTHNAME(full_date)                      AS month_name,
        QUARTER(full_date)                        AS quarter,
        YEAR(full_date)                           AS year,

        DAYOFWEEKISO(full_date) IN (6, 7)         AS is_weekend,
        DAYOFWEEKISO(full_date) NOT in (6, 7)     AS is_weekday,
        DAYOFWEEKISO(full_date) NOT IN (6, 7)     AS is_trading_day,
        full_date = LAST_DAY(full_date, 'MONTH')  AS is_month_end,
        full_date = LAST_DAY(full_date, 'QUARTER') AS is_quarter_end

    FROM date_spine
    WHERE full_date <= CURRENT_DATE() + INTERVAL '1 YEAR'
)

SELECT
    0                       AS date_key,
    '1900-01-01'::DATE      AS full_date,
    'Unknown'               AS day_of_week_name,
    0                       as day_of_week_num,
    0                       AS day_of_month,
    0                       AS week_of_year,
    0                       AS month_num,
    'Unknown'               AS month_name,
    0                       AS quarter,
    0                       AS year,
    FALSE                   AS is_weekend,
    FALSE                   AS is_weekday,
    FALSE                   AS is_trading_day,
    FALSE                   AS is_month_end,
    FALSE                   AS is_quarter_end

UNION ALL

SELECT *
FROM calendar_dates

-- ============================================================
-- HOW GENERATOR WORKS:
--   TABLE(GENERATOR(ROWCOUNT => N)) produces N rows
--   SEQ4() assigns each row a sequential integer starting at 0
--   DATEADD adds that integer as days to your start date
--   The WHERE clause trims the end so you don't generate
--   unnecessary future dates beyond what you need
--
-- HOW TO FIND YOUR DATE RANGE:
--   Run this in Snowflake to check your source data:
--
--   SELECT MIN(TRADE_DATE), MAX(TRADE_DATE) FROM RAW.LASTN_FI_STOCKS;
--   SELECT MIN(DATE), MAX(DATE) FROM RAW.LASTN_FI_WEATHER;
--
-- TODO: Add additional calendar attributes that would be useful
--       for your analysis (e.g., IS_MONTH_END, IS_QUARTER_END,
--       FISCAL_YEAR if relevant to your business questions)
-- ============================================================
        );
      
  