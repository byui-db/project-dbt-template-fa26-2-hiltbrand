SELECT *
FROM PROJECT_DB.MODELED.fct_daily_stocks_ABRAHAMA
WHERE
    (direction = 'UP' AND daily_change <= 0)
    OR (direction = 'DOWN' AND daily_change >= 0)
    OR (direction = 'FLAT' AND daily_change <> 0)