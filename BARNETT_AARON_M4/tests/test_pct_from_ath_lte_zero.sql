-- Singular test (M6 Test A): PCT_FROM_ATH must always be <= 0
-- A stock's close price cannot exceed its all-time high.
select
    SYMBOL,
    TRADE_DATE,
    CLOSE,
    ALL_TIME_HIGH,
    PCT_FROM_ATH
from {{ ref('stock_news_daily') }}
where PCT_FROM_ATH > 0
