
  
    

        create or replace transient table PROJECT_DB.MODELED.fct_daily_weather_ABRAHAMA
         as
        (-- ============================================================
-- fct_daily_weather
-- Fact table: one row per city per observation day
-- Grain: CITY + DATE
-- Source: PROJECT_DB.MODELED.raw_weather_ABRAHAMA
-- ============================================================
--
-- Accepts cleaned weather readings from staging into the warehouse
-- layer. This is the simplest fact table in the project — it is
-- largely a pass-through from staging with the grain explicitly
-- defined. Marts that need weather data must reference this table
-- via ref(), never reach back to raw_weather directly.
--
-- COLUMNS TO BUILD:
--
--   Keys:
--     DATE, CITY
--
--   Weather measurements (from raw_weather):
--     MAX_TEMP, MIN_TEMP, PRECIP, MAX_WIND
--
-- HINT:
--   Unlike fct_daily_stocks, this fact table does not require a JOIN
--   or aggregation. Focus on selecting and naming your columns clearly.
--   If your weather pipeline adds new columns (e.g., humidity, UV index)
--   add them here so marts inherit them automatically.
--
-- ============================================================

-- TODO: Write your SELECT statement below
SELECT
    COALESCE(c.city_key, 0) AS city_key,
    COALESCE(d.date_key, 0) AS date_key,

    r.date,
    r.city,
    r.max_temp,
    r.min_temp,
    r.precip,
    r.max_wind

FROM PROJECT_DB.MODELED.raw_weather_ABRAHAMA AS r

LEFT JOIN PROJECT_DB.MODELED.dim_weather_cities_ABRAHAMA AS c
    ON r.city = c.city

LEFT JOIN PROJECT_DB.MODELED.dim_date_ABRAHAMA AS d
    ON r.date = d.full_date
        );
      
  