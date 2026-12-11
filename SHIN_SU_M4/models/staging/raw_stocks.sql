WITH cleaned AS (
    SELECT
        UPPER(TRIM(symbol)) AS symbol,
        datetime::DATE AS trade_date,
        open::FLOAT AS open,
        high::FLOAT AS high,
        low::FLOAT AS low,
        close::FLOAT AS close,
        volume::NUMBER(38,0) AS volume,
        datetime AS source_datetime,
        id AS source_id
    FROM {{ source('snowbearair', 'STOCK_SHIN_S') }}
)

SELECT
    symbol,
    trade_date,
    open,
    high,
    low,
    close,
    volume
FROM cleaned
WHERE open IS NOT NULL
    AND close IS NOT NULL

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY symbol, trade_date
    ORDER BY source_datetime DESC, source_id DESC
) = 1
