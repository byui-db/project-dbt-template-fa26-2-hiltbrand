-- ============================================================
-- weather_market_conditions
-- DA Mart: daily weather at financial hub cities alongside
--          broad market performance
-- Grain: CITY + DATE
-- Sources: {{ ref('fct_daily_weather') }}, {{ ref('dim_weather_cities') }},
--          {{ ref('fct_daily_stocks') }}, {{ ref('dim_date') }}
-- Client: Data Analyst — exploring weather vs market correlations
-- ============================================================
--
-- This mart answers: "How did weather at financial hub cities
-- relate to broad market performance on the same day?"
--
-- COLUMNS TO BUILD:
--
--   From fct_daily_weather (driving table):
--     DATE, CITY, MAX_TEMP, MIN_TEMP, PRECIP, MAX_WIND
--
--   From dim_weather_cities (joined on CITY):
--     AVG_MAX_TEMP  — alias as CITY_NORMAL_MAX_TEMP
--
--   Calculated in this mart:
--     TEMP_DEVIATION_FROM_NORMAL  — how far today's temp is from
--                                   the city's historical average
--
--   From fct_daily_stocks (aggregated across all symbols for that DATE):
--     STOCKS_TRACKED   — count of distinct symbols trading that day
--     AVG_PCT_CHANGE   — average daily return across all symbols
--     AVG_DAILY_RANGE  — average intraday range across all symbols
--     TOTAL_MARKET_VOLUME — sum of all symbol volumes
--     STOCKS_UP        — count of symbols where DIRECTION = 'UP'
--     STOCKS_DOWN      — count of symbols where DIRECTION = 'DOWN'
--     STOCKS_FLAT      — count of symbols where DIRECTION = 'FLAT'
--
-- AGGREGATION HINT:
--   This mart joins weather (one row per city per day) to stocks
--   (many rows per day — one per symbol). You must aggregate the
--   stocks data by DATE before or during your JOIN to avoid fan-out.
--   Think carefully about your GROUP BY.
--
-- TEST HINT:
--   STOCKS_UP + STOCKS_DOWN + STOCKS_FLAT must equal STOCKS_TRACKED
--   for every row. A singular test in Sprint 6 will verify this.
--   If it fails, your direction count logic has a bug.
--
-- ============================================================

-- TODO: Write your SELECT statement below
-- select 1 as placeholder  -- placeholder so the template compiles; DELETE this line when you write your own SELECT
WITH stock_day_agg AS (
    SELECT 
        dd.date_key,
        COUNT(s.symbol) as stocks_tracked,
        AVG(s.pct_change) as avg_pct_change,
        AVG(s.daily_range) as avg_daily_range,
        SUM(s.VOLUME) as total_market_volume,
        COUNT_IF(s.direction = 'UP') AS stocks_up,
        COUNT_IF(s.direction = 'DOWN') AS stocks_down,
        COUNT_IF(s.direction = 'FLAT') AS stocks_flat
    FROM {{ ref('fct_daily_stocks') }} s
    JOIN {{ ref('dim_date') }} dd ON dd.date_key = trade_date
    GROUP BY dd.date_key
)

-- SELECT * FROM stock_day_agg;

SELECT
    w.date as date,
    w.city,
    w.max_temp,
    w.min_temp,
    w.precip,
    w.wind_speed,
    wc.avg_max_temp,
    ABS(w.max_temp - wc.avg_max_temp) AS temp_deviation_from_normal,
    s.stocks_tracked,
    s.avg_pct_change,
    s.stocks_up,
    s.stocks_down,
    s.stocks_flat
FROM {{ ref('fct_daily_weather') }} AS w
JOIN {{ ref('dim_date') }} AS dd
    ON w.date::DATE = dd.date_key
JOIN stock_day_agg AS s
    ON dd.date_key = s.date_key
JOIN {{ ref('dim_weather_cities') }} AS wc
     ON w.city = wc.city
ORDER BY w.date
