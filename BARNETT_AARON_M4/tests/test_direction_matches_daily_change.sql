-- Singular test (M7 Test C): DIRECTION must match DAILY_CHANGE
-- UP => DAILY_CHANGE > 0, DOWN => DAILY_CHANGE < 0, FLAT => DAILY_CHANGE = 0.
select
    SYMBOL,
    TRADE_DATE,
    OPEN,
    CLOSE,
    DAILY_CHANGE,
    DIRECTION
from {{ ref('fct_daily_stocks') }}
where DAILY_CHANGE is null
   or DIRECTION is null
   or (DIRECTION = 'UP' and DAILY_CHANGE <= 0)
   or (DIRECTION = 'DOWN' and DAILY_CHANGE >= 0)
   or (DIRECTION = 'FLAT' and DAILY_CHANGE != 0)
   or DIRECTION not in ('UP', 'DOWN', 'FLAT')
