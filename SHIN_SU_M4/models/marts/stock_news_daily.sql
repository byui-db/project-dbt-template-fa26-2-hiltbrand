WITH news_by_day AS (
    SELECT
        SYMBOL,
        DATE_KEY,
        COUNT(*) AS NEWS_ARTICLE_COUNT,
        LISTAGG(HEADLINE, ' | ')
            WITHIN GROUP (ORDER BY PUBLISHED_AT) AS HEADLINES
    FROM {{ ref('dim_news') }}
    GROUP BY SYMBOL, DATE_KEY
)

SELECT
    f.SYMBOL,
    f.TRADE_DATE,
    f.OPEN,
    f.HIGH,
    f.LOW,
    f.CLOSE,
    f.VOLUME,
    f.DAILY_RANGE,
    f.DAILY_CHANGE,
    f.PCT_CHANGE,
    f.DIRECTION,
    COALESCE(n.NEWS_ARTICLE_COUNT, 0) AS NEWS_ARTICLE_COUNT,
    n.HEADLINES,
    s.ALL_TIME_HIGH,
    s.ALL_TIME_LOW,
    s.AVG_CLOSE_PRICE,
    ROUND(
        (f.CLOSE - s.ALL_TIME_HIGH)
        / NULLIF(s.ALL_TIME_HIGH, 0) * 100, 4
    ) AS PCT_FROM_ATH
FROM {{ ref('fct_daily_stocks') }} f
LEFT JOIN news_by_day n
    ON f.SYMBOL = n.SYMBOL
    AND f.TRADE_DATE = n.DATE_KEY
LEFT JOIN {{ ref('dim_symbols') }} s
    ON f.SYMBOL = s.SYMBOL
