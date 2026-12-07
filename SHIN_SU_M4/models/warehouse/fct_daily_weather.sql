SELECT
    DATE,
    CITY,
    MAX_TEMP,
    MIN_TEMP,
    PRECIP,
    MAX_WIND
FROM {{ ref('raw_weather') }}