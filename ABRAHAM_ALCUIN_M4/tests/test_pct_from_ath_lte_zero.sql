SELECT *
FROM {{ ref('stock_news_daily') }}
WHERE pct_from_ath > 0