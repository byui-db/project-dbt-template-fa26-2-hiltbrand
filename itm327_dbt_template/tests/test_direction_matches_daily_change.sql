SELECT *
FROM {{ ref('fct_daily_stocks') }}
WHERE (daily_change > 0 AND direction <> 'UP')
   OR (daily_change < 0 AND direction <> 'DOWN')
   OR (daily_change = 0 AND direction <> 'FLAT')