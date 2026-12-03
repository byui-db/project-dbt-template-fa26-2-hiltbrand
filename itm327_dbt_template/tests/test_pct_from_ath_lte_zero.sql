SELECT *
FROM {{ ref('stock_news_daily') }}
WHERE PCT_FROM_ATH > 0
