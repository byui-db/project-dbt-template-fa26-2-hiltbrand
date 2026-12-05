-- close can never be above the all time high, so this should always be 0 rows
select
    symbol,
    trade_date,
    close,
    all_time_high,
    pct_from_ath
from {{ ref('stock_news_daily') }}
where pct_from_ath > 0
