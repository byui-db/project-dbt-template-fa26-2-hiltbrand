-- direction should line up with daily_change, anything returned means the case statement is off
select
    symbol,
    trade_date,
    daily_change,
    direction
from {{ ref('fct_daily_stocks') }}
where (direction = 'UP' and daily_change <= 0)
   or (direction = 'DOWN' and daily_change >= 0)
   or (direction = 'FLAT' and daily_change != 0)
