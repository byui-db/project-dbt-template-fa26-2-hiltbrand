-- SELECT MIN(TRADE_DATE), MAX(TRADE_DATE) FROM PROJECT_DB.STAGING.RAW_STOCKS_SHAWA;
-- SELECT MIN(DATE), MAX(DATE) FROM PROJECT_DB.STAGING.RAW_WEATHER_SHAWA;
-- SELECT symbol, COUNT(*) FROM PROJECT_DB.STAGING.RAW_NEWS_SHAWA
-- GROUP BY symbol;
-- select
--     symbol
--     , min(trade_date) as first_seen_date
--     , max(trade_date) as last_seen_date
--     , count(symbol) as total_trading_days
--     , max(high) as all_time_high
--     , min(low) as all_time_low
--     , avg(close) as avg_close_price
--     , avg(volume) as average_daily_volume
-- from PROJECT_DB.STAGING.RAW_STOCKS_SHAWA
-- group by symbol

-- SELECT symbol FROM PROJECT_DB.STAGING.RAW_NEWS_SHAWA WHERE symbol NOT IN (SELECT symbol FROM PROJECT_DB.STAGING.RAW_STOCKS_SHAWA)

-- SELECT * FROM PROJECT_DB.STAGING.FCT_DAILY_WEATHER_SHAWA;
-- SELECT * FROM PROJECT_DB.STAGING.FCT_DAILY_STOCKS_SHAWA;

-- SELECT
--     a.date AS weather_date,
--     b.trade_date AS stock_date
-- FROM PROJECT_DB.STAGING.FCT_DAILY_WEATHER_SHAWA AS a
-- INNER JOIN PROJECT_DB.STAGING.FCT_DAILY_STOCKS_SHAWA AS b
--    ON a.date::DATE = b.trade_date::DATE
-- WHERE stock_date IS NULL
-- ORDER BY weather_date DESC;

-- SELECT DISTINCT f.symbol
-- FROM PROJECT_DB.STAGING.FCT_DAILY_STOCKS_SHAWA AS f
-- LEFT JOIN PROJECT_DB.STAGING.RAW_STOCKS_SHAWA AS r
--     ON f.symbol = r.symbol
-- WHERE r.symbol IS NULL

-- SELECT * 
-- FROM PROJECT_DB.STAGING.FCT_DAILY_STOCKS_SHAWA
-- LEFT JOIN PROJECT_DB.STAGING.DIM_DATE_SHAWA dd ON dd.date_key = trade_date
-- ORDER BY dd.date_key DESC;


--     SELECT
--         COUNT(symbol),
--         COUNT(*)
--     FROM PROJECT_DB.STAGING.FCT_DAILY_STOCKS_SHAWA 
--     GROUP BY
--         trade_date,
--         symbol
--     HAVING COUNT(*) > 1

-- WITH stock_day_agg AS (
--     SELECT 
--         dd.date_key,
--         COUNT(s.symbol) as stocks_tracked,
--         AVG(s.pct_change) as avg_pct_change,
--         AVG(s.daily_range) as avg_daily_range,
--         SUM(s.VOLUME) as total_market_volume,
--         COUNT_IF(s.direction = 'UP') AS stocks_up,
--         COUNT_IF(s.direction = 'DOWN') AS stocks_down,
--         COUNT_IF(s.direction = 'FLAT') AS stocks_flat
--     FROM PROJECT_DB.STAGING.FCT_DAILY_STOCKS_SHAWA s
--     JOIN PROJECT_DB.MODELED.DIM_DATE_SHAWA dd ON dd.date_key = trade_date
--     GROUP BY dd.date_key
-- )

-- -- SELECT * FROM stock_day_agg;

-- SELECT
--     w.date,
--     w.city,
--     w.max_temp,
--     w.min_temp,
--     w.precip,
--     w.wind_speed,
--     wc.avg_max_temp,
--     ABS(w.max_temp - wc.avg_max_temp) AS temp_deviation_from_normal,
--     s.stocks_tracked,
--     s.avg_pct_change,
--     s.stocks_up,
--     s.stocks_down,
--     s.stocks_flat
-- FROM PROJECT_DB.MODELED.FCT_DAILY_WEATHER_SHAWA AS w
-- JOIN PROJECT_DB.MODELED.DIM_DATE_SHAWA AS dd
--     ON w.date::DATE = dd.date_key
-- JOIN stock_day_agg AS s
--     ON dd.date_key = s.date_key
-- JOIN PROJECT_DB.MODELED.DIM_WEATHER_CITIES_SHAWA AS wc
--      ON w.city = wc.city
-- ORDER BY w.date;

SELECT * FROM PROJECT_DB.STAGING.MARKET_VOLATILITY_METRICS_SHAWA;
    
        
