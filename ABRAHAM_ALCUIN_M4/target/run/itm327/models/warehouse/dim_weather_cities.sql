
  
    

        create or replace transient table PROJECT_DB.MODELED.dim_weather_cities_ABRAHAMA
         as
        (-- ============================================================
-- dim_weather_cities
-- Dimension table: one row per financial hub city
-- Grain: CITY
-- Source: PROJECT_DB.MODELED.raw_weather_ABRAHAMA
-- ============================================================
--
-- Contains climatological statistics for each city tracked by
-- your weather pipeline. Marts that analyze market performance
-- by geography join against this table to compare current
-- conditions against historical norms for that city.
--
-- COLUMNS TO BUILD:
--
--   Key:
--     CITY
--
--   Date range this city appears in your weather data:
--     FIRST_OBSERVATION_DATE  — earliest DATE for this city
--     LAST_OBSERVATION_DATE   — latest DATE for this city
--     TOTAL_OBSERVATION_DAYS  — count of observation days
--
--   Typical conditions (averages across the full history):
--     AVG_MAX_TEMP      — round to 2 decimal places
--     AVG_MIN_TEMP      — round to 2 decimal places
--     AVG_DAILY_PRECIP  — round to 2 decimal places
--     AVG_MAX_WIND      — round to 2 decimal places
--
--   Extreme conditions:
--     HOTTEST_DAY_TEMP    — highest MAX_TEMP ever recorded
--     COLDEST_DAY_TEMP    — lowest MIN_TEMP ever recorded
--     WETTEST_DAY_PRECIP  — highest single day precipitation
--
-- HINT:
--   Like dim_symbols, this table collapses many daily rows into
--   one descriptive row per CITY. The average columns become the
--   "normal" baseline that your weather mart uses to calculate
--   how much today's conditions deviate from historical norms.
--
-- HINT:
--   Add a city-to-exchange mapping if you want to associate each
--   city with a specific stock exchange (e.g., New York → NYSE/NASDAQ).
--
-- ============================================================

-- TODO: Write your SELECT statement below
With city_stats AS(
SELECT
    city, 
    min(date) as first_observation_date,
    max(date) as last_observation_date,
    count(*) as total_observation_days,
    round(avg(max_temp),2) as avg_max_temp,
    round(avg(min_temp),2) as avg_min_temp,
    round(avg(precip), 2) as avg_daily_precip,
    round(avg(max_wind),2) as avg_max_wind,

    max(max_temp) as hottest_day_temp,
    min(min_temp) as coldest_day_temp,
    max(precip) as wettest_day_precip

FROM PROJECT_DB.MODELED.raw_weather_ABRAHAMA
   GROUP BY city
),

numbered_cities AS (
    SELECT
        ROW_NUMBER() OVER (ORDER BY city) AS city_key,
        city,
        first_observation_date,
        last_observation_date,
        total_observation_days,
        avg_max_temp,
        avg_min_temp,
        avg_daily_precip,
        avg_max_wind,
        hottest_day_temp,
        coldest_day_temp,
        wettest_day_precip
    FROM city_stats
)

SELECT
    0                       AS city_key,
    'Unknown'               AS city,
    '1900-01-01'::DATE      AS first_observation_date,
    '1900-01-01'::DATE      AS last_observation_date,
    0                       AS total_observation_days,
    0                       AS avg_max_temp,
    0                       AS avg_min_temp,
    0                       as avg_daily_precip,
    0                       AS avg_max_wind,
    0                       AS hottest_day_temp,
    0                       AS coldest_day_temp,
    0                       AS wettest_day_precip

UNION ALL

select
    city_key,
    city,
    first_observation_date,
    last_observation_date,
    total_observation_days,
    avg_max_temp,
    avg_min_temp,
    avg_daily_precip,
    avg_max_wind,
    hottest_day_temp,
    coldest_day_temp,
    wettest_day_precip
FROM numbered_cities
        );
      
  