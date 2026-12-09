SELECT *
FROM {{ ref('weather_market_conditions') }}
WHERE STOCKS_UP + STOCKS_DOWN + STOCKS_FLAT <> STOCKS_TRACKED