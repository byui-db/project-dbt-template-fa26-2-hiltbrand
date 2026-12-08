SELECT
    sym.SYMBOL_KEY,
    d.DATE_KEY,
    s.SYMBOL,
    s.TRADE_DATE,
    s.OPEN,
    s.HIGH,
    s.LOW,
    s.CLOSE,
    s.VOLUME,
    s.HIGH - s.LOW AS DAILY_RANGE,
    s.CLOSE - s.OPEN AS DAILY_CHANGE,
    ROUND(
        (s.CLOSE - s.OPEN) / NULLIF(s.OPEN, 0) * 100, 4
    ) AS PCT_CHANGE,
    CASE
        WHEN s.CLOSE > s.OPEN THEN 'UP'
        WHEN s.CLOSE < s.OPEN THEN 'DOWN'
        ELSE 'FLAT'
    END AS DIRECTION
FROM {{ ref('raw_stocks') }} s
LEFT JOIN {{ ref('dim_symbols') }} sym
    ON s.SYMBOL = sym.SYMBOL
LEFT JOIN {{ ref('dim_date') }} d
    ON s.TRADE_DATE = d.DATE_KEY