WITH cleaned AS (
    SELECT
        date::DATE AS date,
        UPPER(TRIM(city)) AS city,
        max_temp::FLOAT AS max_temp,
        min_temp::FLOAT AS min_temp,
        COALESCE(precip::FLOAT, 0) AS precip,
        COALESCE(max_wind::FLOAT, 0) AS max_wind

    FROM {{ source('snowbearair', 'WEATHER_SHIN_S') }}
)

SELECT
    date,
    city,
    max_temp,
    min_temp,
    precip,
    max_wind
FROM cleaned

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY city, date
    ORDER BY date DESC,
             max_temp DESC,
             min_temp DESC,
             precip DESC,
             max_wind DESC
) = 1