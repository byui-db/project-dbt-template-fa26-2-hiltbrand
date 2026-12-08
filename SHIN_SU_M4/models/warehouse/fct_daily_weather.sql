SELECT
    c.CITY_KEY,
    d.DATE_KEY,
    w.CITY,
    w.DATE,
    w.MAX_TEMP,
    w.MIN_TEMP,
    w.PRECIP,
    w.MAX_WIND
FROM {{ ref('raw_weather') }} w
LEFT JOIN {{ ref('dim_weather_cities') }} c
    ON w.CITY = c.CITY
LEFT JOIN {{ ref('dim_date') }} d
    ON w.DATE = d.DATE_KEY