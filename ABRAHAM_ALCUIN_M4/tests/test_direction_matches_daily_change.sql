SELECT *
FROM {{ ref('fct_daily_stocks') }}
WHERE
    (direction = 'UP' AND daily_change <= 0)
    OR (direction = 'DOWN' AND daily_change >= 0)
    OR (direction = 'FLAT' AND daily_change <> 0)