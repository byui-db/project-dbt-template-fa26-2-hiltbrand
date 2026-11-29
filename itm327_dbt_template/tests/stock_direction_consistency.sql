-- Verify that stock direction matches daily change.
-- This test should return zero rows.

SELECT
    SYMBOL,
    TRADE_DATE,
    DAILY_CHANGE,
    DIRECTION
FROM {{ ref('fct_daily_stocks') }}
WHERE
    DAILY_CHANGE IS NULL
    OR DIRECTION IS NULL
    OR (DAILY_CHANGE > 0 AND DIRECTION <> 'UP')
    OR (DAILY_CHANGE < 0 AND DIRECTION <> 'DOWN')
    OR (DAILY_CHANGE = 0 AND DIRECTION <> 'FLAT')